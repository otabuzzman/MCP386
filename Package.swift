// swift-tools-version: 5.7
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "MCP386",
    products: [
        // Products define the executables and libraries a package produces, and make them visible to other packages.
        .executable(
            name: "sample",
            targets: ["sample"]),
        .library(
            name: "i80386",
            targets: ["i80386"]),
    ],
    dependencies: [
        // Dependencies declare other packages that this package depends on.
        // .package(url: /* package url */, from: "1.0.0"),
    ],
    targets: [
        // Targets are the basic building blocks of a package. A target can define a module or a test suite.
        // Targets can depend on other targets in this package, and on products in packages this package depends on.
        .executableTarget(
            name: "sample",
            dependencies: ["i80386"],
            sources: [
                "MCP386.swift",
                ],
            swiftSettings: [
                .define("DEBUG", .when(configuration: .debug)),
                ]),
        .target(
            name: "i80386",
            dependencies: [],
            sources: [
                "Globals.swift",
                "Types.swift",
                "I80386.swift",
                "I80386+Memory.swift",
                "BinaryInteger+Extensions.swift",
                "String+Extensions.swift",
                "Memory+IO.swift",
                ],
            swiftSettings: [
                .define("DEBUG", .when(configuration: .debug)),
                ]),
        .testTarget(
            name: "suite",
            dependencies: ["i80386"],
            sources: [
                "Globals.swift",
                "Types.swift",
                "BinaryInteger+Extensions.swift",
                "String+Extensions.swift",
                "Memory+IO.swift",
                ],
            swiftSettings: [
                .define("DEBUG", .when(configuration: .debug)),
                ]),
    ]
)
