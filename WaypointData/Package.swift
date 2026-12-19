// swift-tools-version: 6.4
// swift-tools-version over angir hvilken Swift-versjon som minst trengs for å bygge pakken.

import PackageDescription

let package = Package(
    name: "WaypointData",
    platforms: [
        .iOS(.v27),
        // Bare for at `swift test` skal kunne kjøre testene på Mac-en. Selve appen er bare for iOS.
        .macOS(.v27)
    ],
    products: [
        .library(
            name: "WaypointData",
            targets: ["WaypointData"]
        ),
    ],
    dependencies: [
        .package(path: "../WaypointFoundation"),
    ],
    targets: [
        .target(
            name: "WaypointData",
            dependencies: ["WaypointFoundation"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
                .defaultIsolation(MainActor.self),
            ]
        ),
        .testTarget(
            name: "WaypointDataTests",
            dependencies: ["WaypointData", "WaypointFoundation"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
                .defaultIsolation(MainActor.self),
            ]
        ),
    ]
)
