<p align="left">
  <a href="https://pub.dartlang.org/packages/bucketeer_flutter_client_sdk">
    <img src="https://img.shields.io/pub/v/bucketeer_flutter_client_sdk.svg">
  </a>
</p>

# Bucketeer Client-side SDK for Flutter

[Bucketeer](https://bucketeer.io) is an open-source platform created by [CyberAgent](https://www.cyberagent.co.jp/en) to help teams make better decisions, reduce deployment lead time and release risk through feature flags. Bucketeer offers advanced features like dark launches and staged rollouts that perform limited releases based on user attributes, devices, and other segments.

[Getting started](https://docs.bucketeer.io/sdk/client-side/flutter) using Bucketeer SDK.

## Installation

See our [documentation](https://docs.bucketeer.io/sdk/client-side/flutter) to install the SDK.

### Requirements

- Flutter 3.44 or later (Dart 3.12 or later)
- iOS 13.0 or later. On iOS, the SDK is installed through Swift Package Manager, which Flutter enables by default from 3.44. CocoaPods isn't supported since 3.0.0 because [CocoaPods trunk is read-only](https://blog.cocoapods.org/CocoaPods-Specs-Repo/). If you turned off Swift Package Manager, turn it back on with `flutter config --enable-swift-package-manager`.

Apps that can't meet these requirements can keep using 2.x, which uses iOS SDK 2.3.2 through CocoaPods.

## Contributing

We would ❤️ for you to contribute to Bucketeer and help improve it! Anyone can use and enjoy it!

Please follow our contribution guide [here](https://docs.bucketeer.io/contribution-guide/contributing/).

## Development

### Install the dependencies

```sh
make deps
```

### Build

#### Build SDK for Android

```sh
make build-android
```

#### Build SDK for iOS

```sh
make build-ios
```

To build or run the example app on iOS, check your Flutter version first:

- **Flutter 3.50 or later**: the repository folder can have any name.
- **Flutter below 3.50**: the repository folder must be named `bucketeer_flutter_client_sdk`. Clone it with that name:

  ```sh
  git clone https://github.com/bucketeer-io/flutter-client-sdk.git bucketeer_flutter_client_sdk
  ```

  Otherwise, Swift Package Manager fails with `unable to override package 'bucketeer_flutter_client_sdk' because its identity 'flutter-client-sdk' doesn't match` ([flutter/flutter#186881](https://github.com/flutter/flutter/issues/186881)).

Apps that install the SDK from pub.dev aren't affected.

#### Try a real-time flag update (SSE)

The example app uses the feature tag `flutter`. Before you run it, create a feature flag with the feature tag `flutter` in your Bucketeer console.

- On iOS, check the folder name first (see [Build SDK for iOS](#build-sdk-for-ios)).
- Run the example app:

  ```sh
  cd example && flutter run --dart-define=API_KEY=<API_KEY> --dart-define=API_ENDPOINT=<API_ENDPOINT>
  ```

- Enter your flag in **Feature Flag Id**.
- Turn on the **Streaming** switch at the bottom of the screen (off by default, the same as the SDK). Flipping it destroys the client and starts it again in the new mode. The setting is kept after the app restarts.
- In the Bucketeer console, change the value of the flag.
- Watch the **Current value** line. It changes in about a second. With the switch off, the same change takes up to 60 seconds (the polling interval).

#### Update the iOS SDK

Change the `ios-client-sdk` version in `ios/bucketeer_flutter_client_sdk/Package.swift` to an [iOS SDK release](https://github.com/bucketeer-io/ios-client-sdk/releases).

### Tests

#### Unit test

```sh
make unit-test
```

#### E2E

To run the E2E test, set the following environment variables before running it.

- E2E_API_ENDPOINT
- E2E_API_KEY

```sh
make e2e BKT_API_KEY=<API_KEY> BKT_API_ENDPOINT=<API_ENDPOINT>
```

### Other commands

For other commands, please take a look at the [Makefile](https://github.com/bucketeer-io/flutter-client-sdk/blob/main/Makefile).

## License

Apache License 2.0, see [LICENSE](https://github.com/bucketeer-io/ios-client-sdk/blob/main/LICENSE).
