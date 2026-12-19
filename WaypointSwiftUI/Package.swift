// swift-tools-version: 6.4
// swift-tools-version over angir hvilken Swift-versjon som minst trengs for å bygge pakken.

import PackageDescription

let package = Package(
    name: "WaypointSwiftUI",
    platforms: [
        .iOS(.v27)
    ],
    products: [
        .library(
            name: "WaypointSwiftUI",
            targets: ["WaypointSwiftUI"]
        ),
    ],
    dependencies: [
        .package(path: "../WaypointFoundation"),
        .package(path: "../WaypointMocks"),
    ],
    targets: [
        .target(
            name: "WaypointSwiftUI",
            dependencies: ["WaypointFoundation", "WaypointMocks"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
                .defaultIsolation(MainActor.self),
            ]
        ),
    ]
)
