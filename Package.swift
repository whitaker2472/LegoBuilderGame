// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LegoBuilderGame",
    platforms: [
        .macOS(.v12),
        .iOS(.v14)
    ],
    products: [
        .executable(name: "LegoBuilderGame", targets: ["LegoBuilderGame"])
    ],
    targets: [
        .executableTarget(
            name: "LegoBuilderGame",
            path: "Sources"
        )
    ]
)