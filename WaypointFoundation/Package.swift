// swift-tools-version: 6.4
// swift-tools-version over angir hvilken Swift-versjon som minst trengs for å bygge pakken.

import PackageDescription

let package = Package(
    name: "WaypointFoundation",
    platforms: [
        .iOS(.v27),
        .macOS(.v27)
    ],
    products: [
        .library(
            name: "WaypointFoundation",
            targets: ["WaypointFoundation"]
        ),
    ],
    dependencies: [
    ],
    targets: [
        .target(
            name: "WaypointFoundation",
            dependencies: [],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
                .defaultIsolation(MainActor.self),
            ]
        ),
        .testTarget(
            name: "WaypointFoundationTests",
            dependencies: ["WaypointFoundation"]
        ),
    ]
)
