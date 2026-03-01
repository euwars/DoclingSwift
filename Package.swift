// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "DoclingSwift",
  platforms: [
    .macOS(.v14),
  ],
  products: [
    .library(
      name: "DoclingSwift",
      targets: ["DoclingSwift"],
    ),
  ],
  dependencies: [
    .package(url: "https://github.com/swiftlang/swift-testing.git", branch: "main"),
  ],
  targets: [
    .target(
      name: "DoclingSwift",
    ),
    .testTarget(
      name: "DoclingSwiftTests",
      dependencies: [
        "DoclingSwift",
        .product(name: "Testing", package: "swift-testing"),
      ],
    ),
  ],
)
