// swift-tools-version: 5.9

import PackageDescription

// FlutterFramework is intentionally not declared as a dependency: it only exists on Flutter 3.41+,
// and declaring it breaks package resolution on the older Flutter versions this plugin supports.
let package = Package(
    name: "bucketeer_flutter_client_sdk",
    platforms: [
        .iOS("12.0")
    ],
    products: [
        .library(name: "bucketeer-flutter-client-sdk", targets: ["bucketeer_flutter_client_sdk"])
    ],
    dependencies: [
        // Keep in sync with ios/Frameworks/Bucketeer.xcframework, which the podspec ships to CocoaPods users.
        .package(url: "https://github.com/bucketeer-io/ios-client-sdk.git", exact: "2.4.0")
    ],
    targets: [
        .target(
            name: "bucketeer_flutter_client_sdk",
            dependencies: [
                .product(name: "Bucketeer", package: "ios-client-sdk")
            ]
        )
    ]
)
