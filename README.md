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

On Flutter versions before 3.50, the example app only builds for iOS when the repository is cloned into a folder named `bucketeer_flutter_client_sdk` ([flutter/flutter#186881](https://github.com/flutter/flutter/issues/186881)). Otherwise, Swift Package Manager fails with `unable to override package 'bucketeer_flutter_client_sdk' because its identity 'flutter-client-sdk' doesn't match`. Apps that install the SDK from pub.dev aren't affected.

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
