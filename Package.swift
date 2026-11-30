// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ActiivCore",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "ActiivCore", targets: ["ActiivCore"])
    ],
    targets: [
        .target(
            name: "ActiivCore",
            path: "ActiivWatchApp/Core"
        ),
        .testTarget(
            name: "ActiivCoreTests",
            dependencies: ["ActiivCore"],
            path: "ActiivCoreTests"
        )
    ],
    swiftLanguageModes: [.v5]
)
