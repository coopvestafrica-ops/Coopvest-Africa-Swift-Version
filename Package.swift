// swift-tools-version:5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "CoopvestAfrica",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(
            name: "CoopvestAfrica",
            targets: ["CoopvestAfrica"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-nio.git", from: "2.60.0"),
    ],
    targets: [
        .target(
            name: "CoopvestAfrica",
            dependencies: [
                .product(name: "NIO", package: "swift-nio"),
            ],
            path: "Sources/CoopvestAfrica",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "CoopvestAfricaTests",
            dependencies: ["CoopvestAfrica"],
            path: "Tests/CoopvestAfricaTests"
        ),
    ]
)
