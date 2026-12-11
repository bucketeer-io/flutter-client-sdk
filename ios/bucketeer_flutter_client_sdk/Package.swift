// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "bucketeer_flutter_client_sdk",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "bucketeer-flutter-client-sdk", targets: ["bucketeer_flutter_client_sdk"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
        .package(url: "https://github.com/bucketeer-io/ios-client-sdk.git", exact: "2.4.0")
    ],
    targets: [
        .target(
            name: "bucketeer_flutter_client_sdk",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                .product(name: "Bucketeer", package: "ios-client-sdk")
            ]
        )
    ]
)
