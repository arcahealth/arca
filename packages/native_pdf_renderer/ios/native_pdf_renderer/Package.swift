// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "native_pdf_renderer",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "native-pdf-renderer", targets: ["native_pdf_renderer"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "native_pdf_renderer_objc_gen",
            dependencies: [],
            publicHeadersPath: "."
        ),
        .target(
            name: "native_pdf_renderer",
            dependencies: [
                "native_pdf_renderer_objc_gen",
                .product(name: "FlutterFramework", package: "FlutterFramework"),
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        ),
    ]
)
