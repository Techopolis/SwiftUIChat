// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SwiftUIChat",
    platforms: [
        .macOS(.v15),
        .iOS(.v18),
        .visionOS(.v2),
    ],
    products: [
        .library(
            name: "SwiftUIChat",
            targets: ["SwiftUIChat"]
        )
    ],
    targets: [
        .target(
            name: "SwiftUIChat"
        ),
        .testTarget(
            name: "SwiftUIChatTests",
            dependencies: ["SwiftUIChat"]
        ),
    ]
)
