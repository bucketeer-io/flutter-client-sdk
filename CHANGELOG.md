# Changelog

## [3.0.0](https://github.com/bucketeer-io/flutter-client-sdk/compare/v2.2.2...v3.0.0) (2026-12-15)


### ⚠ BREAKING CHANGES

* The iOS SDK is installed only through Swift Package Manager. The minimum versions are now Flutter 3.44, Dart 3.12, and iOS 13.0.

### Features

* remove cocoapods support ([#43](https://github.com/bucketeer-io/flutter-client-sdk/issues/43)) ([50cf9aa](https://github.com/bucketeer-io/flutter-client-sdk/commit/50cf9aa3977ad51193469e29a890afe937ee14ff))
* support SSE for update evaluation ([#48](https://github.com/bucketeer-io/flutter-client-sdk/issues/48)) ([9d7400f](https://github.com/bucketeer-io/flutter-client-sdk/commit/9d7400f37302fd99f3c382df581808ac2f6f3ae9))

<!-- native-sdk-changes:start -->

### Native SDK Changes

This release also brings the following changes from the underlying native SDKs.

#### iOS SDK ([v2.3.2...v2.4.0](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.3.2...v2.4.0))

##### Features

* add the HOLDOUT evaluation reason ([ios-client-sdk#152](https://github.com/bucketeer-io/ios-client-sdk/issues/152))
* **example:** add a streaming switch and real-time update demo ([ios-client-sdk#142](https://github.com/bucketeer-io/ios-client-sdk/issues/142))
* support SSE for update evaluation ([ios-client-sdk#145](https://github.com/bucketeer-io/ios-client-sdk/issues/145))

##### Bug Fixes

* make the user holder safe to use from two threads ([ios-client-sdk#157](https://github.com/bucketeer-io/ios-client-sdk/issues/157))
* **scheduler:** switch tasks only when the app really leaves or returns ([ios-client-sdk#141](https://github.com/bucketeer-io/ios-client-sdk/issues/141))

#### Android SDK ([v2.3.1...v2.4.0](https://github.com/bucketeer-io/android-client-sdk/compare/v2.3.1...v2.4.0))

##### Features

* add the HOLDOUT evaluation reason ([android-client-sdk#277](https://github.com/bucketeer-io/android-client-sdk/issues/277))
* **sample:** add a streaming switch to the sample app ([android-client-sdk#261](https://github.com/bucketeer-io/android-client-sdk/issues/261))
* support SSE for update evaluation ([android-client-sdk#269](https://github.com/bucketeer-io/android-client-sdk/issues/269))

##### Bug Fixes

* read an unknown reason type as ERROR_EXCEPTION, as documented ([android-client-sdk#278](https://github.com/bucketeer-io/android-client-sdk/issues/278))
* **user:** make UserHolder safe to update and read from two threads ([android-client-sdk#259](https://github.com/bucketeer-io/android-client-sdk/issues/259))

<!-- native-sdk-changes:end -->

## [2.2.2](https://github.com/bucketeer-io/flutter-client-sdk/compare/v2.2.1...v2.2.2) (2026-06-18)


### Miscellaneous

* bump ios sdk version to 2.3.2 ([#38](https://github.com/bucketeer-io/flutter-client-sdk/issues/38)) ([a824b17](https://github.com/bucketeer-io/flutter-client-sdk/commit/a824b17f10fa7868531a4c425b0a4a76826b05e7))
## [2.2.1](https://github.com/bucketeer-io/flutter-client-sdk/compare/v2.2.0...v2.2.1) (2026-05-13)


### Miscellaneous

* update iOS SDK to 2.3.1 ([#36](https://github.com/bucketeer-io/flutter-client-sdk/issues/36)) ([9304acb](https://github.com/bucketeer-io/flutter-client-sdk/commit/9304acb935caddc7f08f455b4a86d6361336b566))
## [2.2.0](https://github.com/bucketeer-io/flutter-client-sdk/compare/v2.1.2...v2.2.0) (2026-05-11)

### Features

- update wrapper SDK's sourceId and version ([#31](https://github.com/bucketeer-io/flutter-client-sdk/issues/31)) ([ed5a914](https://github.com/bucketeer-io/flutter-client-sdk/commit/ed5a9147109da3106fc19b11dd1517b878f6f35e))

### Build System

- **deps:** update iOS SDK to [v2.3.0](https://github.com/bucketeer-io/ios-client-sdk/releases/tag/v2.3.0) and Android SDK to [v2.3.1](https://github.com/bucketeer-io/android-client-sdk/releases/tag/v2.3.1) ([ed5a914](https://github.com/bucketeer-io/flutter-client-sdk/commit/ed5a9147109da3106fc19b11dd1517b878f6f35e))

### Native SDK Changes

This release also brings the following changes from the underlying native SDKs.

#### iOS SDK ([v2.2.1...v2.3.0](https://github.com/bucketeer-io/ios-client-sdk/compare/v2.2.1...v2.3.0))

##### Features

- add detailed reason error types ([ios-client-sdk#100](https://github.com/bucketeer-io/ios-client-sdk/issues/100))
- auto retry on deployment-related 499 errors ([ios-client-sdk#114](https://github.com/bucketeer-io/ios-client-sdk/issues/114))
- thread-safe user attribute update tracking and safe reading/updating of evaluations ([ios-client-sdk#116](https://github.com/bucketeer-io/ios-client-sdk/issues/116))

##### Bug Fixes

- initialization request cancelled by poller on slow network ([ios-client-sdk#118](https://github.com/bucketeer-io/ios-client-sdk/issues/118))

##### Miscellaneous

- allow to set wrapper SDK info (sourceId & version) ([ios-client-sdk#115](https://github.com/bucketeer-io/ios-client-sdk/issues/115))

##### Build System

- update the minimum deployment target version to 12.0 ([ios-client-sdk#110](https://github.com/bucketeer-io/ios-client-sdk/issues/110))

#### Android SDK ([v2.2.1...v2.3.1](https://github.com/bucketeer-io/android-client-sdk/compare/v2.2.1...v2.3.1))

##### Features

- add detailed reason error types ([android-client-sdk#241](https://github.com/bucketeer-io/android-client-sdk/issues/241))
- auto retry on deployment-related 499 errors ([android-client-sdk#240](https://github.com/bucketeer-io/android-client-sdk/issues/240))
- thread-safe for user attribute update tracking and safe reading/updating for evaluations ([android-client-sdk#242](https://github.com/bucketeer-io/android-client-sdk/issues/242))

##### Bug Fixes

- measure latencySecond with monotonic high-resolution clock ([android-client-sdk#250](https://github.com/bucketeer-io/android-client-sdk/issues/250))
- missing request read and write timeout settings ([android-client-sdk#237](https://github.com/bucketeer-io/android-client-sdk/issues/237))
- e2e fail because userAttributesUpdated should be bool ([android-client-sdk#230](https://github.com/bucketeer-io/android-client-sdk/issues/230))
- prevent logger leaks when destroying and not working when building the client ([android-client-sdk#227](https://github.com/bucketeer-io/android-client-sdk/issues/227))
- wrapperSdkVersion is required when setting wrapperSdkSourceId ([android-client-sdk#231](https://github.com/bucketeer-io/android-client-sdk/issues/231))
- concurrentModificationException when sending evaluation update events ([android-client-sdk#219](https://github.com/bucketeer-io/android-client-sdk/issues/219))

##### Miscellaneous

- allow setting the wrapper sdk version & source id for open feature support ([android-client-sdk#226](https://github.com/bucketeer-io/android-client-sdk/issues/226))

##### Build System

- **deps:** downgrade kotlin to 2.0.21 for app compatibility ([android-client-sdk#223](https://github.com/bucketeer-io/android-client-sdk/issues/223))

## [2.1.2](https://github.com/bucketeer-io/flutter-client-sdk/compare/v2.1.1...v2.1.2) (2025-03-11)

### Bug Fixes

- **android:** cache not being updated in the background after initialized ([#25](https://github.com/bucketeer-io/flutter-client-sdk/issues/25)) ([0e78ff5](https://github.com/bucketeer-io/flutter-client-sdk/commit/0e78ff53c5c0fd4ba9dd24742ba0b2f4fecd30e1))

## [2.1.1](https://github.com/bucketeer-io/flutter-client-sdk/compare/v2.1.0...v2.1.1) (2024-11-27)

### Build System

- **deps:** update ios/android sdk to 2.2.1 ([#22](https://github.com/bucketeer-io/flutter-client-sdk/issues/22)) ([82e757a](https://github.com/bucketeer-io/flutter-client-sdk/commit/82e757a5b9902af9909723dc3c13ea9c299940bb))

## [2.1.0](https://github.com/bucketeer-io/flutter-client-sdk/compare/2.0.0...v2.1.0) (2024-09-17)

### Features

- get variation details by variation type ([#19](https://github.com/bucketeer-io/flutter-client-sdk/issues/19)) ([f59d6be](https://github.com/bucketeer-io/flutter-client-sdk/commit/f59d6be91e14d7752fd17538738f7a77f87a0494))

### Build System

- **deps:** update deps using the Flutter version 3.19.2 ([#21](https://github.com/bucketeer-io/flutter-client-sdk/issues/21)) ([743e534](https://github.com/bucketeer-io/flutter-client-sdk/commit/743e534a9bace488dda65e9647281097d8087115))

## 2.0.0 (2024-04-09)

This version brings the **BREAKING CHANGES**.

- Removed the gRPC dependency (Response time was improved by **50% faster**)
- Improved SDK metrics
- Changed SDK initialization process
- Changed the get variation interfaces (`booleanVariation`, `stringVariation`, etc.)
- Added `flush` interface to manually send events in the DB to the server if needed
- Added `addEvaluationUpdateListener` interface so the user can listen when the evaluations change in the DB
- Added background polling (The SDK will continue polling the latest data from the server even if in the background)
- Now the SDK flushes events when the app enters the background

See [the documentation](https://docs.bucketeer.io/sdk/client-side/flutter) for the 2.0.0 version.

### Features

- initial implementation ([#2](https://github.com/bucketeer-io/flutter-client-sdk/issues/2)) ([63954e9](https://github.com/bucketeer-io/flutter-client-sdk/commit/63954e9584c1c929258541b3f63e781df0440ff5))
