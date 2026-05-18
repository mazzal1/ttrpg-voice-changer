// swift-tools-version: 5.9
import PackageDescription

var products: [Product] = [
    .library(
        name: "VoiceChangerCore",
        targets: ["VoiceChangerCore"]
    )
]

var targets: [Target] = [
    .target(
        name: "VoiceChangerCore"
    ),
    .testTarget(
        name: "VoiceChangerCoreTests",
        dependencies: ["VoiceChangerCore"]
    )
]

#if os(macOS)
products.append(
    .executable(
        name: "TTRPGVoiceChangerApp",
        targets: ["TTRPGVoiceChangerApp"]
    )
)

targets.append(
    .executableTarget(
        name: "TTRPGVoiceChangerApp",
        dependencies: ["VoiceChangerCore"],
        resources: [.process("Resources")]
    )
)
#endif

let package = Package(
    name: "ttrpg-voice-changer",
    platforms: [
        .macOS(.v13)
    ],
    products: products,
    targets: targets
)
