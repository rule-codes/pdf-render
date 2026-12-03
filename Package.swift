// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "pdf-render",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "PDF Rendering", targets: ["PDF Rendering"]),
        .library(name: "PDF Rendering Test Support", targets: ["PDF Rendering Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/iso-32000", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/geometry", branch: "main", traits: ["Affine"]),
        .package(url: "https://github.com/rule-codes/direction", branch: "main"),
        .package(url: "https://github.com/rule-codes/renderer", branch: "main", traits: ["Byte"]),
        .package(
            url: "https://github.com/rule-codes/copy-on-write",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/layout",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/property",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/axis",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/space",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/pair",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ownership",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "PDF Rendering",
            dependencies: [
                .product(name: "ISO 32000", package: "iso-32000"),
                .product(name: "ISO 32000 Flate", package: "iso-32000"),
                .product(name: "ISO 32000 Shared", package: "iso-32000"),
                .product(name: "Geometry", package: "geometry"),
                .product(name: "RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "Renderer", package: "renderer"),
                .product(name: "Renderer Document", package: "renderer"),
                .product(name: "Copy on Write Macro", package: "copy-on-write"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Layout", package: "layout"),
                .product(name: "Axis", package: "axis"),
                .product(name: "Direction", package: "direction"),
                .product(name: "Property", package: "property"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Byte", package: "byte"),
            ]
        ),
        .target(
            name: "PDF Rendering Test Support",
            dependencies: [
                .target(name: "PDF Rendering"),
                .product(
                    name: "Space Test Support",
                    package: "space"
                ),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "PDF Rendering Tests",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .target(name: "PDF Rendering"),
                .target(name: "PDF Rendering Test Support"),
            ],
            path: "Tests/PDF Rendering Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("Lifetimes"),
        .enableUpcomingFeature("InferIsolatedConformances"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
