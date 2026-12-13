// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ToneKit",
    platforms: [.iOS(.v18), .macOS(.v14)],
    products: [
        .library(name: "AmpMapper", targets: ["AmpMapper"]),
        .library(name: "ToneLibrary", targets: ["ToneLibrary"]),
    ],
    targets: [
        .target(name: "AmpMapper", resources: [.process("Resources")]),
        .target(name: "ToneLibrary", dependencies: ["AmpMapper"]),
        .testTarget(name: "AmpMapperTests", dependencies: ["AmpMapper"]),
        .testTarget(name: "ToneLibraryTests", dependencies: ["ToneLibrary"]),
    ]
)
