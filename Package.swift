// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "Geomagnetism",
    platforms: [
        .iOS(.v15),
        .macOS(.v12),
        .watchOS(.v8),
        .tvOS(.v15),
    ],
    products: [
        .library(name: "Geomagnetism", targets: ["Geomagnetism"]),
    ],
    targets: [
        .target(
            name: "Geomagnetism",
            path: "Sources/Geomagnetism"
        ),
        .testTarget(
            name: "GeomagnetismTests",
            dependencies: ["Geomagnetism"],
            path: "Tests/GeomagnetismTests"
        ),
    ]
)
