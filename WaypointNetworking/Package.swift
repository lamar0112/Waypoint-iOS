// swift-tools-version: 6.4
// swift-tools-version over angir hvilken Swift-versjon som minst trengs for å bygge pakken.

import PackageDescription

let package = Package(
    name: "WaypointNetworking",
    platforms: [
        .iOS(.v27),
        .macOS(.v27)
    ],
    products: [
        .library(
            name: "WaypointNetworking",
            targets: ["WaypointNetworking"]
        ),
    ],
    dependencies: [
        .package(path: "../WaypointFoundation"),
    ],
    targets: [
        .target(
            name: "WaypointNetworking",
            dependencies: ["WaypointFoundation"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ]
        ),
        .testTarget(
            name: "WaypointNetworkingTests",
            dependencies: ["WaypointNetworking", "WaypointFoundation"],
            resources: [.copy("Fixtures")]
        ),
    ]
)
