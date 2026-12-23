import 'package:bucketeer_example/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:bucketeer_flutter_client_sdk/bucketeer_flutter_client_sdk.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ua_client_hints/ua_client_hints.dart';

import 'constant.dart';

const keyUserId = 'key_user_id';
const keyEnableStreaming = 'key_enable_streaming';

Future<Map<String, String>> userMap() async {
  final uaData = await userAgentData();
  return {
    'platform': uaData.platform, // e.g.. 'Android'
    'platformVersion': uaData.platformVersion, // e.g.. '10'
    'device': uaData.device, // e.g.. 'coral'
    'appName': uaData.package.appName, // e.g.. 'SampleApp'
    'appVersion': uaData.package.appVersion, // e.g.. '1.0.0'
    'packageName': uaData.package.packageName, // e.g.. 'jp.wasabeef.ua'
    'buildNumber': uaData.package.buildNumber, // e.g.. '1'
  };
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<StatefulWidget> createState() {
    return _AppState();
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class _AppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const MyHomePage(title: 'Bucketeer Demo'),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    super.dispose();
    WidgetsBinding.instance.removeObserver(this);
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    implements BKTEvaluationUpdateListener {
  final flagController =
      TextEditingController(text: Constants.exampleFeatureId);
  final goalController = TextEditingController(text: 'bucketeer-goal-id');
  final userIdController = TextEditingController(text: Constants.exampleUserId);

  String? _listenToken;
  String _flagValue = '-';
  bool _streaming = false;

  // True while the client starts or restarts. It locks the controls that
  // restart the client, so two restarts can't overlap.
  bool _restarting = true;

  @override
  void initState() {
    super.initState();
    _startApp();
  }

  @override
  void dispose() {
    final listenToken = _listenToken;
    if (listenToken != null) {
      BKTClient.instance.removeEvaluationUpdateListener(listenToken);
    }
    super.dispose();
  }

  @override
  void onUpdate() {
    // EvaluationUpdateListener onUpdate()
    debugPrint("EvaluationUpdateListener.onUpdate() called");
    _refreshFlagValue();
    showSnackbar(title: 'onUpdate', message: 'Evaluations updated');
  }

  Future<void> _startApp() async {
    // Generate UserId for Demo
    final prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString(keyUserId);
    if (userId == null) {
      userId = 'demo-userId-${DateTime.now().millisecondsSinceEpoch}';
      await prefs.setString(keyUserId, userId);
    }
    _streaming = prefs.getBool(keyEnableStreaming) ?? false;
    final result = await _startClient(_buildUser(userId));
    if (result.isFailure) {
      debugPrint(result.asFailure.message);
    }
    _setRestarting(false);
  }

  BKTConfig _buildConfig() {
    return BKTConfigBuilder()
        .apiKey(Constants.apiKey)
        .apiEndpoint(Constants.apiEndpoint)
        .featureTag(Constants.exampleFeatureTag)
        .debugging(true)
        .eventsMaxQueueSize(Constants.exampleEventMaxQueueSize)
        .eventsFlushInterval(Constants.exampleEventsFlushInterval)
        .pollingInterval(Constants.examplePollingInterval)
        .backgroundPollingInterval(Constants.exampleBackgroundPollingInterval)
        .enableStreaming(_streaming)
        .appVersion("1.0.0")
        .build();
  }

  BKTUser _buildUser(String userId) {
    return BKTUserBuilder()
        .id(userId)
        .customAttributes({'app_version': "1.2.3"}).build();
  }

  Future<BKTResult<void>> _startClient(BKTUser user) async {
    final result =
        await BKTClient.initialize(config: _buildConfig(), user: user);
    // destroy() removes every listener, so each new client needs it again.
    // Added even when initialize fails: after a timeout or a network error the
    // client keeps running and can still receive updates.
    _listenToken = await BKTClient.instance.addEvaluationUpdateListener(this);
    await _refreshFlagValue();
    return result;
  }

  // Shows the value of the flag in the "Feature Flag Id" field, so a change
  // from the server is visible without pressing a button.
  Future<void> _refreshFlagValue() async {
    final featureId = flagController.text.trim();
    // Any flag type can be read as a string.
    final value = featureId.isEmpty
        ? '-'
        : await BKTClient.instance
            .stringVariation(featureId, defaultValue: 'default value');
    if (!mounted) return;
    setState(() => _flagValue = value);
  }

  void _setRestarting(bool restarting) {
    if (!mounted) return;
    setState(() => _restarting = restarting);
  }

  // Streaming is part of BKTConfig, which is fixed per client, so changing it
  // needs a destroy and initialize.
  Future<void> _switchStreaming(bool enabled) async {
    setState(() {
      _streaming = enabled;
      _restarting = true;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyEnableStreaming, enabled);

    final currentUser = await BKTClient.instance.currentUser();
    final user = currentUser.isSuccess
        ? currentUser.asSuccess.data
        : _buildUser(prefs.getString(keyUserId)!);

    await BKTClient.instance.destroy();
    final result = await _startClient(user);
    _setRestarting(false);

    if (result.isSuccess || result.asFailure.exception is BKTTimeoutException) {
      showSnackbar(
          title: 'Streaming',
          message: enabled ? 'Streaming is on.' : 'Streaming is off.');
    } else {
      showSnackbar(
          title: 'initialize',
          message: 'Failed with error ${result.asFailure.message}');
    }
  }

  Future<void> _getStringVariation(String featureId) async {
    final result = await BKTClient.instance
        .stringVariation(featureId, defaultValue: 'default value');
    debugPrint('getStringVariation: $result');
    showSnackbar(title: 'getStringVariation', message: result);
  }

  Future<void> _getIntVariation(String featureId) async {
    final result =
        await BKTClient.instance.intVariation(featureId, defaultValue: 0);
    debugPrint('getIntVariation: $result');
    showSnackbar(title: 'getIntVariation', message: '$result');
  }

  Future<void> _getDoubleVariation(String featureId) async {
    final result =
        await BKTClient.instance.doubleVariation(featureId, defaultValue: 0.0);
    debugPrint('getDoubleVariation: $result');
    showSnackbar(title: 'getDoubleVariation', message: '$result');
  }

  Future<void> _getBoolVariation(String featureId) async {
    final result =
        await BKTClient.instance.boolVariation(featureId, defaultValue: false);
    debugPrint('getBoolVariation: $result');
    showSnackbar(title: 'getBoolVariation', message: '$result');
  }

  Future<void> _getObjectVariation(String featureId) async {
    final result = await BKTClient.instance
        .objectVariation(featureId, defaultValue: const BKTNumber(1.0));
    debugPrint('objectVariation: $result');
    showSnackbar(title: 'objectVariation', message: '${result.toJson()}');
  }

  Future<void> _getEvaluation(String featureId) async {
    // ignore: deprecated_member_use
    final result = await BKTClient.instance.evaluationDetails(featureId);
    debugPrint('Successful get evaluation details');
    if (result != null) {
      showSnackbar(
          title: 'getEvaluation(${result.toString()})',
          message: 'Successful the evaluation.');
    }
  }

  Future<void> _getJSONVariation(String featureId) async {
    final result =
        // ignore: deprecated_member_use
        await BKTClient.instance.jsonVariation(featureId, defaultValue: {});
    debugPrint('getJSONVariation: $result');
    showSnackbar(title: 'getJSONVariation', message: '$result');
  }

  Future<void> _sendGoal(String goalId) async {
    await BKTClient.instance.track(goalId, value: 3.1412);
    showSnackbar(title: 'sendGoal', message: 'Successful the send goal.');
  }

  Future<void> _switchUser(String userId) async {
    // Note: Please initialize the Bucketeer again when switching the user
    final user = _buildUser(userId);
    _setRestarting(true);

    await BKTClient.instance.destroy();

    final result = await _startClient(user);

    if (result.isSuccess || result.asFailure.exception is BKTTimeoutException) {
      /// BKTClient.initialize success
      const client = BKTClient.instance;
      await client.updateUserAttributes(
        {'app_version': "1.2.4"},
      );
      showSnackbar(title: 'setUser', message: 'Successful the switchUser.');
    } else {
      /// Print the error
      showSnackbar(
          title: 'initialize',
          message: 'Failed with error ${result.asFailure.message}');
    }
    _setRestarting(false);
  }

  Future<void> _getCurrentUser() async {
    final userRs = await BKTClient.instance.currentUser();
    userRs.ifSuccess((user) {
      showSnackbar(
          title: 'getUser(${user.id})', message: user.attributes.toString());
    });
    userRs.ifFailure((message, exception) {
      showSnackbar(title: 'currentUser', message: 'Failed with error $message');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SizedBox(height: 36.0),
                  const Text(
                    'Feature Flag Id',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextFormField(
                    controller: flagController,
                    decoration: const InputDecoration(
                        hintText: 'bucketeer-feature-flag'),
                    onFieldSubmitted: (_) => _refreshFlagValue(),
                  ),
                  const SizedBox(height: 12),
                  Text('Current value: $_flagValue'),
                  const SizedBox(height: 12),
                  const Text('GET VARIATION',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                          child: const Text('GET String param'),
                          onPressed: () async {
                            return _getStringVariation(flagController.text);
                          }),
                      TextButton(
                          child: const Text('GET int param'),
                          onPressed: () async {
                            return _getIntVariation(flagController.text);
                          }),
                      TextButton(
                          child: const Text('GET double params'),
                          onPressed: () async {
                            return _getDoubleVariation(flagController.text);
                          }),
                      TextButton(
                          child: const Text('GET bool params'),
                          onPressed: () async {
                            return _getBoolVariation(flagController.text);
                          }),
                      TextButton(
                          child: const Text('GET object params'),
                          onPressed: () async {
                            return _getObjectVariation(flagController.text);
                          }),
                      TextButton(
                          child: const Text('GET json params'),
                          onPressed: () async {
                            return _getJSONVariation(flagController.text);
                          }),
                      TextButton(
                          child: const Text('GET evaluation'),
                          onPressed: () async {
                            return _getEvaluation(flagController.text);
                          }),
                    ],
                  ),
                  const SizedBox(height: 36.0),
                  const Text(
                    'Goal Id',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextFormField(
                    controller: goalController,
                    decoration: InputDecoration(hintText: goalController.text),
                  ),
                  TextButton(
                      child: const Text('SEND GOAL'),
                      onPressed: () async {
                        return _sendGoal(goalController.text);
                      }),
                  const SizedBox(height: 36.0),
                  const Text(
                    'User Id',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextFormField(
                    controller: userIdController,
                    decoration:
                        InputDecoration(hintText: userIdController.text),
                  ),
                  Row(
                    children: [
                      TextButton(
                          onPressed: _restarting
                              ? null
                              : () async {
                                  return _switchUser(userIdController.text);
                                },
                          child: const Text('SWITCH USER')),
                      TextButton(
                        child: const Text('GET CURRENT USER'),
                        onPressed: () async {
                          return _getCurrentUser();
                        },
                      )
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Streaming'),
                    value: _streaming,
                    onChanged: _restarting ? null : _switchStreaming,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
