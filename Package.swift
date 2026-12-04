// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "Refreshable",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "Refreshable", targets: ["Refreshable"]),
        .library(name: "RefreshableStyles", targets: ["RefreshableStyles"]),
    ],
    targets: [
        .target(name: "Refreshable"),
        .target(name: "RefreshableStyles", dependencies: ["Refreshable"]),
        .testTarget(name: "RefreshableTests", dependencies: ["Refreshable"]),
        .testTarget(
            name: "RefreshableStylesTests",
            dependencies: ["RefreshableStyles", "Refreshable"]
        ),
    ],
    // Swift 6 enforces complete strict concurrency checking for every target.
    swiftLanguageModes: [.v6]
)
