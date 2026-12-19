// swift-tools-version: 6.4
// swift-tools-version over angir hvilken Swift-versjon som minst trengs for å bygge pakken.

import PackageDescription

let package = Package(
    name: "WaypointLocation",
    platforms: [
        .iOS(.v27)
    ],
    products: [
        .library(
            name: "WaypointLocation",
            targets: ["WaypointLocation"]
        ),
    ],
    dependencies: [
        .package(path: "../WaypointFoundation"),
    ],
    targets: [
        .target(
            name: "WaypointLocation",
            dependencies: ["WaypointFoundation"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
                .defaultIsolation(MainActor.self),
            ]
        ),
    ]
)
