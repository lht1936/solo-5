// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "DiskAndNetworkManager",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "DiskAndNetworkManager",
            targets: ["DiskAndNetworkManager"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "DiskAndNetworkManager",
            path: "Sources"
        )
    ]
)
