// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ResonancePlayground",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(name: "Engine", targets: ["Engine"]),
        .library(name: "Game", targets: ["Game"]),
        .library(name: "UI", targets: ["UI"]),
        .library(name: "Data", targets: ["Data"]),
        .executable(name: "ResonancePlaygroundApp", targets: ["ResonancePlayground"])
    ],
    targets: [
        .target(
            name: "Engine",
            dependencies: []
        ),
        .target(
            name: "Data",
            dependencies: []
        ),
        .target(
            name: "Game",
            dependencies: ["Engine", "Data"]
        ),
        .target(
            name: "UI",
            dependencies: ["Game"],
            resources: []
        ),
        .executableTarget(
            name: "ResonancePlayground",
            dependencies: ["UI"]
        ),
        .testTarget(
            name: "ResonancePlaygroundTests",
            dependencies: ["Game"]
        )
    ]
)
