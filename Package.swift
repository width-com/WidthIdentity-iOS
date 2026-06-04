// swift-tools-version:5.9
//
// Width Identity Verification iOS SDK (1.0.1).
//
// Usage:
//   dependencies: [
//       .package(url: "https://github.com/width-com/WidthIdentity-iOS.git", from: "1.0.1")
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
        .binaryTarget(name: "WidthIdentity", url: "https://maven.width.com/repository/sdk-releases/com/width/identity/WidthIdentity/1.0.1/WidthIdentity-1.0.1.zip",  checksum: "80e73f020d6765348d141abf5d9798fd31c22942f40e0ae18240172b99ef534b"),
        .binaryTarget(name: "SecCamera",     url: "https://maven.width.com/repository/sdk-releases/com/width/identity/SecCamera/1.0.1/SecCamera-1.0.1.zip", checksum: "c3cdf59efbdbe5a4f0ea9ed4a7929039cdc8c79781f0cbc919653fee4c108793"),
        .binaryTarget(name: "onnxruntime",   url: "https://maven.width.com/repository/sdk-releases/com/width/identity/onnxruntime/1.0.1/onnxruntime-1.0.1.zip",    checksum: "23709908e4f26bcecd2d220c5eacb57ce0ec6021cb2b633d12a0f0ccdee3deb0"),
    ]
)
