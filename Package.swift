// swift-tools-version:5.9
//
// WIDTH Identity Verification iOS SDK (KYC/KYB) — 1.0.5
// https://www.width.com/
// © 2014 - 2026 WIDTH Pte. Ltd. — Proprietary. Contact: long@width.com
//
// Usage:
//   dependencies: [
//       .package(url: "https://github.com/width-com/WidthIdentity-iOS.git", from: "1.0.5")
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
//   NSPhotoLibraryUsageDescription
import PackageDescription

let package = Package(
    name: "WidthIdentity-iOS",
    platforms: [.iOS(.v16)],
    products: [
        // Single aggregated product — SPM auto-embeds every binaryTarget listed
        // here into the app (the dynamic OCR frameworks must ship with the app).
        .library(name: "WidthIdentity", targets: [
            "WidthIdentity", "SecCamera", "onnxruntime",
            "Veriff", "DocumentReader", "DocumentReaderCore", "RegulaCommon",
        ])
    ],
    targets: [
        .binaryTarget(name: "WidthIdentity", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/WidthIdentity/1.0.5/WidthIdentity-1.0.5.zip",  checksum: "1de0e1aafb81f126d497d64686de736afded4ab8bf02e212427a16a2842c5b06"),
        .binaryTarget(name: "SecCamera",     url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/SecCamera/1.0.5/SecCamera-1.0.5.zip", checksum: "2f11d2decd0c939e6ac9d173b0fe14f09fba8adc9d519a7d3c8c7332890eeb97"),
        .binaryTarget(name: "onnxruntime",   url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/onnxruntime/1.0.5/onnxruntime-1.0.5.zip",    checksum: "5eb5f4ebb613edd7435cd7e8c06c97110f75327fc27315a293d8318f7e35b292"),
        .binaryTarget(name: "Veriff", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/Veriff/1.0.5/Veriff-1.0.5.zip", checksum: "cdf6383fbd3d9ea6e8a0cdaf83fe202ca52cfa2b0cc6c0d6383ae25bb5d36bbb"),
        .binaryTarget(name: "DocumentReader", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/DocumentReader/1.0.5/DocumentReader-1.0.5.zip", checksum: "36382ef6c82aa75694f550f12bb4f719ba27d6ce792aa110a39d6066c0acce98"),
        .binaryTarget(name: "DocumentReaderCore", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/DocumentReaderCore/1.0.5/DocumentReaderCore-1.0.5.zip", checksum: "83769be72ff9559daae2cb0e0a503efc8bbdb790776a515ead4f497b8ee61e40"),
        .binaryTarget(name: "RegulaCommon", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/RegulaCommon/1.0.5/RegulaCommon-1.0.5.zip", checksum: "3c24e57d1e61c27aaaef0d7956de1c8e81431ad44e0ec195c38569fc585b55b3"),
    ]
)
