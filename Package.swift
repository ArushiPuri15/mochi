// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Mochi",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "Mochi", targets: ["Mochi"])],
    targets: [
        .executableTarget(
            name: "Mochi",
            resources: [.process("Resources")]
        )
    ]
)
