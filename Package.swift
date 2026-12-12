// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WalkoutPlayback",
    products: [.library(name: "PlaybackCore", targets: ["PlaybackCore"])],
    targets: [
        .target(name: "PlaybackCore", path: "Sources/Playback"),
        .testTarget(name: "PlaybackCoreTests", dependencies: ["PlaybackCore"], path: "Tests")
    ]
)
