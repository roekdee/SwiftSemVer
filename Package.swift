// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SwiftSemVer",
    products: [
        .library(
            name: "SwiftSemVer",
            targets: ["SwiftSemVer"]
        ),
    ],
    targets: [
        .target(
            name: "SwiftSemVer"
        ),
        .testTarget(
            name: "SwiftSemVerTests",
            dependencies: ["SwiftSemVer"]
        ),
    ]
)
