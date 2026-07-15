// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "BeijingFushengji",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "BeijingFushengji", targets: ["BeijingFushengjiApp"])
    ],
    targets: [
        .executableTarget(
            name: "BeijingFushengjiApp",
            path: "Sources/BeijingFushengjiApp",
            resources: [
                .copy("Resources/Sounds"),
                .copy("Resources/Legacy"),
                .copy("Resources/Events")
            ]
        ),
        .testTarget(
            name: "BeijingFushengjiTests",
            dependencies: ["BeijingFushengjiApp"],
            path: "Tests/BeijingFushengjiTests"
        )
    ]
)
