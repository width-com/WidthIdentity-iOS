// swift-tools-version:5.9
//
// WIDTH Identity Verification iOS SDK (KYC/KYB) — 1.0.17
// https://www.width.com/
// © 2014 - 2026 WIDTH Pte. Ltd. — Proprietary. Contact: long@width.com
//
// Usage:
//   dependencies: [
//       .package(url: "https://github.com/width-com/WidthIdentity-iOS.git", from: "1.0.17")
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
        .binaryTarget(name: "WidthIdentity", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/WidthIdentity/1.0.17/WidthIdentity-1.0.17.zip",  checksum: "82fd75a5fc19fdec41c8c31e3989666e64ddeaef17cf0990301561fc497f8304"),
        .binaryTarget(name: "SecCamera",     url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/SecCamera/1.0.17/SecCamera-1.0.17.zip", checksum: "84ce44db017f39f5c72e7c460f011dc31458451bb30cc8c5583f29da67bc07b5"),
        .binaryTarget(name: "onnxruntime",   url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/onnxruntime/1.0.17/onnxruntime-1.0.17.zip",    checksum: "f067994bc6096693795a7e48685ba7aa1bbcefe706b183523c331ad8560af1b9"),
        .binaryTarget(name: "Veriff", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/Veriff/1.0.17/Veriff-1.0.17.zip", checksum: "d15ff31acf8d95722f64c5ea0a4f1c35dec6167b12237d868dff3dcd3de60f61"),
        .binaryTarget(name: "DocumentReader", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/DocumentReader/1.0.17/DocumentReader-1.0.17.zip", checksum: "c9d7890f67f7b4777f4bd09ae474a2a417559a31feb0e917d99d041644ec231e"),
        .binaryTarget(name: "DocumentReaderCore", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/DocumentReaderCore/1.0.17/DocumentReaderCore-1.0.17.zip", checksum: "f2f7eaa71426fc4cd8963eb091e6f2f657b7fc5fc25bcd45d9057b97b6221abb"),
        .binaryTarget(name: "RegulaCommon", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/RegulaCommon/1.0.17/RegulaCommon-1.0.17.zip", checksum: "be3045d4942c8a06e7178c45822866ddb23a153b8ff7094cd0288a26c2e7adf1"),
        .binaryTarget(name: "AwsLiveness", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/AwsLiveness/1.0.17/AwsLiveness-1.0.17.zip", checksum: "021169276d2c387af3e8421ccd2a54a1e4d4aeaf0caf9f72d83f5c35e25d9a8b"),
    ]
)
