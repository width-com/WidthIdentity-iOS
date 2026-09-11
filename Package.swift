// swift-tools-version:5.9
//
// WIDTH Identity Verification iOS SDK (KYC/KYB) — 1.0.11
// https://www.width.com/
// © 2014 - 2026 WIDTH Pte. Ltd. — Proprietary. Contact: long@width.com
//
// Usage:
//   dependencies: [
//       .package(url: "https://github.com/width-com/WidthIdentity-iOS.git", from: "1.0.11")
//   ]
//   targets: [
//       .target(name: "YourApp", dependencies: [
//           .product(name: "WidthIdentity", package: "WidthIdentity-iOS")
//       ])
//   ]
//
// Then `import WidthIdentity`.
//
// Required Info.plist keys:
//   NSCameraUsageDescription
//   NSMicrophoneUsageDescription   (document verification records anti-fraud background audio;
//                                    the app crashes at runtime without this key)
//   NSPhotoLibraryUsageDescription
//   NSSpeechRecognitionUsageDescription
//                                   (never requested at runtime; App Store ingestion rejects the
//                                    upload with 90683 without it; see the migration notes)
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
        .binaryTarget(name: "WidthIdentity", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/WidthIdentity/1.0.11/WidthIdentity-1.0.11.zip",  checksum: "59ab03e7278923050f77d563ddacec417bfbd4258b72c2c91cab2875084e8d00"),
        .binaryTarget(name: "SecCamera",     url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/SecCamera/1.0.11/SecCamera-1.0.11.zip", checksum: "a578d29266f22ceb954d206aeeaa4cda7b771ca321b9b503c4fb793d2f2900ef"),
        .binaryTarget(name: "onnxruntime",   url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/onnxruntime/1.0.11/onnxruntime-1.0.11.zip",    checksum: "829e86fd82d5729122738c120b29ab5a8d87b425eab4d358037017c0e49395c7"),
        .binaryTarget(name: "Veriff", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/Veriff/1.0.11/Veriff-1.0.11.zip", checksum: "457591a2af0226c399d627fef1cafe769caffc012c473d2305b1aada73225f09"),
        .binaryTarget(name: "DocumentReader", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/DocumentReader/1.0.11/DocumentReader-1.0.11.zip", checksum: "392d2ee257c4743763a99c8fd1cf0bb27da25fbda92fbe75fc6ec0f067ed47ee"),
        .binaryTarget(name: "DocumentReaderCore", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/DocumentReaderCore/1.0.11/DocumentReaderCore-1.0.11.zip", checksum: "46b39a71961e52486e1850cc766ecf42388a74acf2d410c42f1154eb7ca3b2af"),
        .binaryTarget(name: "RegulaCommon", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/RegulaCommon/1.0.11/RegulaCommon-1.0.11.zip", checksum: "81baea688ece4f7042b70561dd4345b8844a40fa5a4dc6690e73e6650d76bc54"),
        .binaryTarget(name: "AwsLiveness", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/AwsLiveness/1.0.11/AwsLiveness-1.0.11.zip", checksum: "c7d997b251336fc20edde69f64b079c9ee310741977d6ba410e4ac29cdf04b19"),
    ]
)
