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
        .binaryTarget(name: "WidthIdentity", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/WidthIdentity/1.0.2/WidthIdentity-1.0.2.zip",  checksum: "62f0e7b6b3589ed623de550185b27db517b2e8f0a7ce28d6af3324d09f7b4a3c"),
        .binaryTarget(name: "SecCamera",     url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/SecCamera/1.0.2/SecCamera-1.0.2.zip", checksum: "85e5bd28efb9ff475ed73d58b08a06b2424de7a09a926b1b27e4e2874141d435"),
        .binaryTarget(name: "onnxruntime",   url: "https://maven.width.com/repository/sdk-releases/com/width/identity/ios/onnxruntime/1.0.2/onnxruntime-1.0.2.zip",    checksum: "1cb92d5ebb20fe6577ec0cde54176891fdd10299357ba504aab80a61b745b0d4"),
    ]
)
