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
        // SwiftGodot dependency from GitHub (pinned to stable commit)
        .package(url: "https://github.com/migueldeicaza/SwiftGodot", revision: "7e4c34ccbc149cd61de3c8fa76a09f84bf5583f5"),
    ],
    targets: [
        // Main plugin target with SwiftGodot dependency
        .target(
            name: "APNsGodotPlugin",
            dependencies: [
                .product(name: "SwiftGodot", package: "SwiftGodot"),
            ],
            swiftSettings: [
                .swiftLanguageMode(.v5)  // Use Swift 5 mode to avoid strict concurrency checking
            ]),
        .testTarget(
            name: "APNsGodotPluginTests",
            dependencies: ["APNsGodotPlugin"]
        ),
    ]
)
