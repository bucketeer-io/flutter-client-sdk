import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:bucketeer_example/constant.dart';
import 'package:bucketeer_flutter_client_sdk/bucketeer_flutter_client_sdk.dart';
import 'package:flutter_test/flutter_test.dart';

import 'constant.dart';

/// The key that can update flags, used only by the streaming flag-change test.
/// Kept here, not in the example app's constants, so the app never references it.
const String publicApiKey = String.fromEnvironment('PUBLIC_API_KEY');

/// The flag the streaming flag-change test writes to. The Android and iOS jobs
/// run at the same time, so each platform writes its own flag. Each run writes
/// a fresh value, and no test reads a previous value back, so they are never
/// restored.
String get featureIdStreaming => Platform.isAndroid
    ? 'feature-flutter-e2e-sse-android-string'
    : 'feature-flutter-e2e-sse-ios-string';

/// Timeouts for the streaming E2E waits.
abstract class StreamingTimeout {
  /// A value or a listener call, as seen by the app.
  static const value = Duration(seconds: 20);

  /// The test's own flag update on the backend.
  static const patchRequest = Duration(seconds: 10);
}

BKTConfig streamingConfig() => BKTConfigBuilder()
    .apiKey(Constants.apiKey)
    .apiEndpoint(Constants.apiEndpoint)
    .featureTag(featureTag)
    .debugging(debugging)
    .appVersion(appVersion)
    // 10 minutes: no poll can deliver a value during a 20 s wait, so only the
    // stream can. If `enableStreaming` did not reach the native SDK, the tests
    // fail instead of passing through a poll.
    .pollingInterval(600000)
    .enableStreaming(true)
    .build();

BKTUser streamingUser() =>
    BKTUserBuilder().id(userId).customAttributes({}).build();

/// Fails with a message naming the setting, instead of a 401 from the server
/// that doesn't say what is missing.
String requirePublicApiKey() {
  if (publicApiKey.isEmpty) {
    fail(
      'PUBLIC_API_KEY is not set (--dart-define, CI secret '
      'BKT_PUBLIC_API_KEY); needed by the streaming flag-change test',
    );
  }
  return publicApiKey;
}

/// Checks [condition] every 100 ms until it holds or [timeout] passes.
/// Returns whether it held in time.
Future<bool> waitUntil(
  Duration timeout,
  Future<bool> Function() condition,
) async {
  final deadline = DateTime.now().add(timeout);
  while (true) {
    if (await condition()) {
      return true;
    }
    if (DateTime.now().isAfter(deadline)) {
      return false;
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}

/// Records the value of [featureId] read at each listener call, instead of
/// only the latest value: an overlapping run can overwrite the flag right
/// after our write.
class RecordingEvaluationListener implements BKTEvaluationUpdateListener {
  RecordingEvaluationListener(this.featureId);

  final String featureId;
  final List<String> observed = [];

  @override
  void onUpdate() {
    BKTClient.instance
        .stringVariation(featureId, defaultValue: '')
        .then(observed.add);
  }
}

/// A value no other run writes, so two overlapping runs never wait for the
/// same value.
String newStreamingTestValue() {
  final suffix = Random().nextInt(0x10000).toRadixString(16).padLeft(4, '0');
  return 'flutter-sse-e2e-${Platform.operatingSystem}-'
      '${DateTime.now().millisecondsSinceEpoch}-$suffix';
}

/// Replaces the value of one variation on the backend. The server replaces the
/// whole variation, so its current name must be sent along with the new value.
Future<void> setVariationValue({
  required String featureId,
  required String variationId,
  required String variationName,
  required String value,
}) async {
  final body = jsonEncode({
    'id': featureId,
    'comment': 'flutter e2e streaming test',
    'variationChanges': [
      {
        'changeType': 'UPDATE',
        'variation': {'id': variationId, 'name': variationName, 'value': value},
      },
    ],
  });
  final endpoint = Constants.apiEndpoint.endsWith('/')
      ? Constants.apiEndpoint.substring(0, Constants.apiEndpoint.length - 1)
      : Constants.apiEndpoint;
  final client = HttpClient();
  try {
    final request = await client
        .patchUrl(Uri.parse('$endpoint/v1/feature'))
        .timeout(StreamingTimeout.patchRequest);
    request.headers
      ..set(HttpHeaders.authorizationHeader, requirePublicApiKey())
      ..contentType = ContentType.json;
    request.write(body);
    final response = await request.close().timeout(
      StreamingTimeout.patchRequest,
    );
    final responseBody = await response
        .transform(utf8.decoder)
        .join()
        .timeout(StreamingTimeout.patchRequest);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      fail(
        'failed to update $featureId: '
        'HTTP ${response.statusCode} $responseBody',
      );
    }
  } finally {
    client.close(force: true);
  }
}
