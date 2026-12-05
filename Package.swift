// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DovizApp",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "DovizApp",
            path: "Sources/DovizApp"
        )
    ]
)
