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
        .library(name: "PDF Render", targets: ["PDF Render"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/pdf", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-32000", branch: "main", traits: ["Flate"]),
        .package(url: "https://github.com/rule-codes/iec-61966", branch: "main"),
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
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "PDF Render",
            dependencies: [
                .product(name: "PDF", package: "pdf"),
                .product(name: "ISO 32000", package: "iso-32000"),
                .product(name: "ISO 32000 Flate", package: "iso-32000"),
                .product(name: "ISO 32000 3 Terms and definitions", package: "iso-32000"),
                .product(name: "IEC 61966", package: "iec-61966"),
                .product(name: "Geometry", package: "geometry"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "Renderer", package: "renderer"),
                .product(name: "Renderer Document", package: "renderer"),
                .product(name: "Copy on Write", package: "copy-on-write"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Layout", package: "layout"),
                .product(name: "Axis", package: "axis"),
                .product(name: "Direction", package: "direction"),
                .product(name: "Property", package: "property"),
                .product(name: "Pair", package: "pair"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Space", package: "space"),
            ]
        ),
        .testTarget(
            name: "PDF Render Tests",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .target(name: "PDF Render"),
                .product(name: "Space", package: "space"),
                .product(name: "ISO 32000", package: "iso-32000"),
                .product(name: "ISO 32000 3 Terms and definitions", package: "iso-32000"),
                .product(name: "Layout", package: "layout"),
                .product(name: "Binary", package: "binary"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
