// swift-tools-version:5.9
//
// WIDTH Identity Verification iOS SDK (KYC/KYB) — 1.0.16
// https://www.width.com/
// © 2014 - 2026 WIDTH Pte. Ltd. — Proprietary. Contact: long@width.com
//
// Usage:
//   dependencies: [
//       .package(url: "https://github.com/width-com/WidthIdentity-iOS.git", from: "1.0.16")
//   ]
//   targets: [
//       .target(name: "YourApp", dependencies: [
//           .product(name: "WidthIdentity", package: "WidthIdentity-iOS")
//       ])
//   ]
//
// Then `import WidthIdentity`.
//
// Required Info.plist keys (see README.md):
//   NSCameraUsageDescription
//   NSMicrophoneUsageDescription
//   NSSpeechRecognitionUsageDescription   (never requested; App Store upload is rejected without it)
import PackageDescription

let package = Package(
    name: "WidthIdentity-iOS",
    platforms: [.iOS(.v16)],
    products: [
        // Single aggregated product — SPM auto-embeds every binaryTarget listed
        // here into the app (the dynamic OCR frameworks must ship with the app).
        .library(name: "WidthIdentity", targets: [
            "WidthIdentity", "SecCamera", "onnxruntime",
            "Veriff",
            "DocumentReader",
            "DocumentReaderCore",
            "RegulaCommon",
            "AwsLiveness",
        ])
    ],
    targets: [
        .binaryTarget(name: "WidthIdentity", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/WidthIdentity/1.0.16/WidthIdentity-1.0.16.zip",  checksum: "cbd82adb219736badb1eb7c3e3d41c4a0387f68a993bafd4aca879f047481407"),
        .binaryTarget(name: "SecCamera",     url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/SecCamera/1.0.16/SecCamera-1.0.16.zip", checksum: "72a6a38f0549f27876ecbf494bba5957a18d58a3afcc5beea3e74fc6521ac3ed"),
        .binaryTarget(name: "onnxruntime",   url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/onnxruntime/1.0.16/onnxruntime-1.0.16.zip",    checksum: "92419d40b9cc100e7dce743bde85bde2e9eab8a3b929ca0448c990415765072c"),
        .binaryTarget(name: "Veriff", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/Veriff/1.0.16/Veriff-1.0.16.zip", checksum: "89dee29d73be6942c0999eb1913ddb931249b978973d8ebd38c24429f45712fd"),
        .binaryTarget(name: "DocumentReader", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/DocumentReader/1.0.16/DocumentReader-1.0.16.zip", checksum: "fe460bd47a81bb3ee3057ad5f641e805c8b67b019a0428de8c2d73c6e093d25c"),
        .binaryTarget(name: "DocumentReaderCore", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/DocumentReaderCore/1.0.16/DocumentReaderCore-1.0.16.zip", checksum: "20948b314bd353989016a942c4a683b2135325f914bb72e3a2c12fdd6415536a"),
        .binaryTarget(name: "RegulaCommon", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/RegulaCommon/1.0.16/RegulaCommon-1.0.16.zip", checksum: "f654394afba4d396756782131b0879c4c8258b741adf6f8b468feda1f94b297d"),
        .binaryTarget(name: "AwsLiveness", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/AwsLiveness/1.0.16/AwsLiveness-1.0.16.zip", checksum: "14de5558943028e2c417f9d7c6d43365ecf7fc01536cd48c90399fb598570783"),
    ]
)
