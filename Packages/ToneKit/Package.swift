// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ToneKit",
    platforms: [.iOS(.v18), .macOS(.v14)],
    products: [
        .library(name: "ToneKit", targets: ["ToneKit"]),
    ],
    targets: [
        .target(name: "ToneKit"),
        .testTarget(name: "ToneKitTests", dependencies: ["ToneKit"]),
    ]
)
