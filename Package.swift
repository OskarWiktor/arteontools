// swift-tools-version:5.5
// The Swift package lives in the swift/ folder. This file stays at the
// root of the repository because Swift Package Manager reads it from there.
import PackageDescription

let package = Package(
    name: "DesignCalc",
    products: [
        .library(name: "DesignCalc", targets: ["DesignCalc"]),
    ],
    targets: [
        .target(name: "DesignCalc", path: "swift/Sources/DesignCalc"),
        .testTarget(
            name: "DesignCalcTests",
            dependencies: ["DesignCalc"],
            path: "swift/Tests/DesignCalcTests"
        ),
    ]
)
