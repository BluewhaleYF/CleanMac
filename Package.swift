// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "CleanMac",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "CleanMacKit", targets: ["CleanMacKit"]),
        .executable(name: "CleanMac", targets: ["CleanMac"])
    ],
    targets: [
        .target(
            name: "CleanMacKit",
            path: "Sources/CleanMacKit"
        ),
        .executableTarget(
            name: "CleanMac",
            dependencies: ["CleanMacKit"],
            path: "Sources/CleanMac"
        ),
        .testTarget(
            name: "CleanMacKitTests",
            dependencies: ["CleanMacKit"],
            path: "Tests/CleanMacKitTests"
        ),
        .testTarget(
            name: "CleanMacTests",
            dependencies: ["CleanMac"],
            path: "Tests/CleanMacTests"
        )
    ]
)
