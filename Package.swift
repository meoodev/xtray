// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "xtray",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "xtray", targets: ["xtray"])
    ],
    targets: [
        .executableTarget(
            name: "xtray",
            path: "Sources/xtray"
        ),
        .testTarget(
            name: "xtrayTests",
            dependencies: ["xtray"],
            path: "Tests/xtrayTests"
        )
    ]
)
