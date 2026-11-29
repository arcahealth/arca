// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "apple_vision_text_recognition",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "apple-vision-text-recognition", targets: ["apple_vision_text_recognition"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "apple_vision_text_recognition_objc_gen",
            dependencies: [],
            publicHeadersPath: "."
        ),
        .target(
            name: "apple_vision_text_recognition",
            dependencies: [
                "apple_vision_text_recognition_objc_gen",
                .product(name: "FlutterFramework", package: "FlutterFramework"),
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        ),
    ]
)
