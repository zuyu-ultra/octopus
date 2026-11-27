// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Octopus",
    defaultLocalization: "zh-Hans",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "OctopusCore",
            targets: ["OctopusCore"]
        ),
        .executable(
            name: "Octopus",
            targets: ["OctopusApp"]
        )
    ],
    targets: [
        .target(
            name: "OctopusCore",
            path: "Sources/OctopusCore"
        ),
        .executableTarget(
            name: "OctopusApp",
            dependencies: ["OctopusCore"],
            path: "Sources/OctopusApp"
        ),
        .testTarget(
            name: "OctopusCoreTests",
            dependencies: ["OctopusCore"],
            path: "Tests/OctopusCoreTests"
        )
    ]
)
