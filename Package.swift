// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "APNsGodotPlugin",
    platforms: [
        .iOS(.v17),  // iOS 17.0+ required by SwiftGodot
    ],
    products: [
        // Dynamic library for Godot plugin
        .library(
            name: "APNsGodotPlugin",
            type: .dynamic,  // Must be dynamic for GDExtension
            targets: ["APNsGodotPlugin"]),
    ],
    dependencies: [
        // SwiftGodot dependency from GitHub
        .package(url: "https://github.com/migueldeicaza/SwiftGodot", branch: "main"),
    ],
    targets: [
        // Main plugin target with SwiftGodot dependency
        .target(
            name: "APNsGodotPlugin",
            dependencies: [
                .product(name: "SwiftGodot", package: "SwiftGodot"),
            ]),
        .testTarget(
            name: "APNsGodotPluginTests",
            dependencies: ["APNsGodotPlugin"]
        ),
    ]
)
