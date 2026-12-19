// swift-tools-version: 6.4
// swift-tools-version over angir hvilken Swift-versjon som minst trengs for å bygge pakken.

import PackageDescription

let package = Package(
    name: "WaypointMocks",
    platforms: [
        .iOS(.v27)
    ],
    products: [
        .library(
            name: "WaypointMocks",
            targets: ["WaypointMocks"]
        ),
    ],
    dependencies: [
        .package(path: "../WaypointFoundation"),
    ],
    targets: [
        .target(
            name: "WaypointMocks",
            dependencies: ["WaypointFoundation"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
                .defaultIsolation(MainActor.self),
            ]
        ),
    ]
)
