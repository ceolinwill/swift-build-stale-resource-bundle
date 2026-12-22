// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Pkg",
    targets: [
        .target(name: "Lib", resources: [
            .copy("a.json"),
        ]),
        .testTarget(name: "LibTests", dependencies: ["Lib"]),
    ]
)
