// swift-tools-version: 5.5
import PackageDescription

let package = Package(
    name: "VoiceInput",
    platforms: [
        .macOS(.v14)
    ],
    targets: [
        .executableTarget(
            name: "VoiceInput",
            path: "Sources/VoiceInput",
            resources: [
                .process("Resources")
            ]
        )
    ]
)
