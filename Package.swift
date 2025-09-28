// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "NextUp",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "NextUp",
            targets: ["NextUp"]),
    ],
    dependencies: [
        .package(url: "https://github.com/nmdias/FeedKit.git", from: "9.1.2")
    ],
    targets: [
        .target(
            name: "NextUp",
            dependencies: ["FeedKit"]),
        .testTarget(
            name: "NextUpTests",
            dependencies: ["NextUp"]),
    ]
)
