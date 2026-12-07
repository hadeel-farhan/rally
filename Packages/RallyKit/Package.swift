// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "RallyKit",
    platforms: [.iOS(.v17), .watchOS(.v10), .macOS(.v14)],
    products: [
        .library(name: "RallyKit", targets: ["RallyKit"])
    ],
    targets: [
        .target(name: "RallyKit"),
        .testTarget(name: "RallyKitTests", dependencies: ["RallyKit"])
    ]
)
