// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "whatwg-dom",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "WHATWG DOM", targets: ["WHATWG DOM"]),
        .library(name: "WHATWG DOM Forest", targets: ["WHATWG DOM Forest"]),
        .library(name: "WHATWG DOM Selectors", targets: ["WHATWG DOM Selectors"]),
    ],
    traits: [
        .trait(name: "Forest", description: "WHATWG DOM Forest: the node trees of the DOM Standard"),
        .trait(
            name: "Selectors",
            description: "WHATWG DOM Selectors: the elements of a tree that a selector matches, the trees included"
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/whatwg-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(url: "https://github.com/rule-codes/w3c-xml", branch: "main"),
        .package(url: "https://github.com/rule-codes/w3c-css", branch: "main"),
    ],
    targets: [
        .target(
            name: "WHATWG DOM",
            dependencies: [
                .product(name: "WHATWG", package: "whatwg-publications")
            ]
        ),
        .target(
            name: "WHATWG DOM Forest",
            dependencies: [
                .target(name: "WHATWG DOM"),
                .product(name: "ASCII", package: "ascii", condition: .when(traits: ["Forest", "Selectors"])),
                .product(name: "W3C XML", package: "w3c-xml", condition: .when(traits: ["Forest", "Selectors"])),
            ]
        ),
        .target(
            name: "WHATWG DOM Selectors",
            dependencies: [
                .target(name: "WHATWG DOM"),
                .target(name: "WHATWG DOM Forest"),
                .product(name: "ASCII", package: "ascii", condition: .when(traits: ["Selectors"])),
                .product(name: "W3C CSS", package: "w3c-css", condition: .when(traits: ["Selectors"])),
                .product(name: "W3C CSS Selectors", package: "w3c-css", condition: .when(traits: ["Selectors"])),
            ]
        ),
        .testTarget(
            name: "WHATWG DOM Tests",
            dependencies: [
                .target(name: "WHATWG DOM")
            ]
        ),
        .testTarget(
            name: "WHATWG DOM Forest Tests",
            dependencies: [
                .target(name: "WHATWG DOM"),
                .target(name: "WHATWG DOM Forest"),
            ]
        ),
        .testTarget(
            name: "WHATWG DOM Selectors Tests",
            dependencies: [
                .target(name: "WHATWG DOM"),
                .target(name: "WHATWG DOM Forest"),
                .target(name: "WHATWG DOM Selectors"),
                .product(name: "W3C CSS", package: "w3c-css", condition: .when(traits: ["Selectors"])),
                .product(name: "W3C CSS Selectors", package: "w3c-css", condition: .when(traits: ["Selectors"])),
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
