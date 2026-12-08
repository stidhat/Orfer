// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "OrferSwift",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        // Core library
        .target(
            name: "OrferLib",
            path: "Sources/OrferLib"
        ),
        // CLI tool
        .executableTarget(
            name: "orfer",
            dependencies: ["OrferLib"],
            path: "Sources/orfer"
        ),
    ]
)
