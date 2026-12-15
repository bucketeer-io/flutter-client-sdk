import 'package:bucketeer_flutter_client_sdk/bucketeer_flutter_client_sdk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'constant.dart';
import 'helper.dart';
import 'streaming_helper.dart';

/// Streaming E2E tests with a direct connection to the backend, as an app has.
///
/// Flutter passes `enableStreaming` to the native SDK and carries its listener
/// calls to Dart. These tests check both: without streaming, the 10 minute
/// polling interval (see `streamingConfig`) can't deliver a value within the
/// 20 s waits, and the Dart listener must see each new value.
///
/// They can't tell whether a value came from the stream or from the native
/// polling fallback: the native SDKs' own E2E tests check that. See
/// `README.md` in this folder.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('streaming test', () {
    tearDown(() async {
      // Each test starts its own client. destroy() also removes the test's
      // listener. The result is ignored: destroy fails harmlessly when
      // initialize failed.
      await BKTClient.instance.destroy();
    });

    testWidgets('testUpdateUserAttributesReEvaluatesOverTheStream', (
      WidgetTester _,
    ) async {
      // feature-flutter-e2e-string has a targeting rule on the E2E backend:
      // app_version "0.0.1" resolves to "value-2" with reason RULE instead of
      // the default "value-1".
      await initializeStreamingClient();
      const client = BKTClient.instance;

      // A timed-out initial fetch is fine: the stream still delivers the value.
      expect(
        await waitUntil(StreamingTimeout.value, () async {
          return await client.stringVariation(
                featureIdString,
                defaultValue: '',
              ) ==
              featureIdStringValue;
        }),
        true,
        reason: '$featureIdStringValue did not arrive',
      );

      final listener = RecordingEvaluationListener(featureIdString);
      await client.addEvaluationUpdateListener(listener);

      final updateResult = await client.updateUserAttributes({
        'app_version': oldAppVersion,
      });
      expect(
        updateResult.isSuccess,
        true,
        reason: 'updateUserAttributes failed: $updateResult',
      );

      expect(
        await waitUntil(StreamingTimeout.value, () async {
          return await client.stringVariation(
                featureIdString,
                defaultValue: '',
              ) ==
              featureIdStringValueUpdate;
        }),
        true,
        reason: '$featureIdStringValueUpdate did not arrive',
      );
      // The listener must see value-2 itself. A call for any other update
      // does not count.
      expect(
        await waitUntil(StreamingTimeout.value, () async {
          return listener.observed.contains(featureIdStringValueUpdate);
        }),
        true,
        reason:
            'the listener never saw $featureIdStringValueUpdate; '
            'observed: ${listener.observed}',
      );
      final details = await client.stringVariationDetails(
        featureIdString,
        defaultValue: '',
      );
      expect(details.reason, 'RULE');
    });

    testWidgets('testFlagChangeOnTheBackendReachesTheApp', (
      WidgetTester _,
    ) async {
      // Fails here, naming the setting, when the write key is missing.
      requirePublicApiKey();

      await initializeStreamingClient();
      const client = BKTClient.instance;

      // Both are sent back with the new value: the server replaces the whole
      // variation.
      late BKTEvaluationDetails<String> details;
      expect(
        await waitUntil(StreamingTimeout.value, () async {
          details = await client.stringVariationDetails(
            featureIdStreaming,
            defaultValue: '',
          );
          return details.variationId.isNotEmpty;
        }),
        true,
        reason:
            '$featureIdStreaming has no evaluation for tag $featureTag; '
            'create it in the console',
      );

      final value = newStreamingTestValue();
      final listener = RecordingEvaluationListener(featureIdStreaming);
      await client.addEvaluationUpdateListener(listener);

      // No wait for the stream to open: an app cannot see that. If the write
      // lands before the stream opens, the value may never arrive and this
      // test fails on its own message.
      await setVariationValue(
        featureId: featureIdStreaming,
        variationId: details.variationId,
        variationName: details.variationName,
        value: value,
      );

      // Every observed value is checked, not only the latest: an overlapping
      // run can overwrite the flag right after our write.
      expect(
        await waitUntil(StreamingTimeout.value, () async {
          return listener.observed.contains(value);
        }),
        true,
        reason: '$value never reached the app; observed: ${listener.observed}',
      );
    });
  });
}

Future<void> initializeStreamingClient() async {
  final result = await E2EBKTClient.initializeWithRetryMechanism(
    config: streamingConfig(),
    user: streamingUser(),
  );
  expect(
    result.isInitializeSuccess(),
    true,
    reason: 'initialize() should succeed or time out: $result',
  );
}
