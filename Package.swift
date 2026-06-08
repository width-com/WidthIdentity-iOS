// swift-tools-version:5.9
//
// WIDTH Identity Verification iOS SDK (KYC/KYB) — 1.0.2
// https://www.width.com/
// © 2014 - 2026 WIDTH Pte. Ltd. — Proprietary. Contact: long@width.com
//
// Usage:
//   dependencies: [
//       .package(url: "https://github.com/width-com/WidthIdentity-iOS.git", from: "1.0.2")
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
        .library(name: "WidthIdentity", targets: ["WidthIdentity", "SecCamera", "onnxruntime"])
    ],
    targets: [
        .binaryTarget(name: "WidthIdentity", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/WidthIdentity/1.0.2/WidthIdentity-1.0.2.zip",  checksum: "755cc08e30c3fe88b2695f6b0739e28870fd65b96d8c81f6888d1b92ef01a940"),
        .binaryTarget(name: "SecCamera",     url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/SecCamera/1.0.2/SecCamera-1.0.2.zip", checksum: "85e5bd28efb9ff475ed73d58b08a06b2424de7a09a926b1b27e4e2874141d435"),
        .binaryTarget(name: "onnxruntime",   url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/onnxruntime/1.0.2/onnxruntime-1.0.2.zip",    checksum: "6e9790ad78a893121fd2f5d9d32edd1f882ce0ad770e3e745a03f818b0b2bc79"),
    ]
)
