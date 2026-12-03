// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let packageTraits: Set<Trait> = [
    .trait(
        name: "XcodeExport",
        description: "Enables Xcode JSON project.xcproj generation and validation via apple/xcode-project-format."
    ),
    .trait(
        name: "Configuration",
        description: "Enables layered theme and workspace configuration via apple/swift-configuration."
    ),
    .trait(
        name: "Diagnostics",
        description: "Enables privacy-aware structured logging and redaction via apple/swift-log and apple/swift-log-oslog."
    ),
    .default(
        enabledTraits: ["XcodeExport", "Configuration", "Diagnostics"]
    ),
]

let upcomingSwiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("MemberImportVisibility"),
    .enableUpcomingFeature("InferIsolatedConformances"),
]

let package = Package(
    name: "SwiftBlocks",
    platforms: [
        .iOS(.v18),
        .macOS(.v15),
        .visionOS(.v2),
    ],
    products: [
        .library(
            name: "SwiftBlocks",
            targets: ["SwiftBlocks"]
        ),
    ],
    traits: packageTraits,
    dependencies: [
        .package(url: "https://github.com/apple/swift-collections.git", from: "1.4.0"),
        .package(url: "https://github.com/apple/xcode-project-format.git", from: "0.1.0"),
        .package(
            url: "https://github.com/apple/swift-configuration.git",
            from: "1.5.0",
            traits: [.defaults]
        ),
        .package(url: "https://github.com/apple/swift-log.git", from: "1.13.0"),
        .package(url: "https://github.com/apple/swift-log-oslog.git", from: "0.1.0"),
    ],
    targets: [
        .target(
            name: "SwiftBlocks",
            dependencies: [
                .product(name: "DequeModule", package: "swift-collections"),
                .product(name: "OrderedCollections", package: "swift-collections"),
                .product(
                    name: "XcodeProjectFormat",
                    package: "xcode-project-format",
                    condition: .when(traits: ["XcodeExport"])
                ),
                .product(
                    name: "Configuration",
                    package: "swift-configuration",
                    condition: .when(traits: ["Configuration"])
                ),
                .product(
                    name: "Logging",
                    package: "swift-log",
                    condition: .when(traits: ["Diagnostics"])
                ),
                .product(
                    name: "SensitivityAttribute",
                    package: "swift-log-oslog",
                    condition: .when(traits: ["Diagnostics"])
                ),
                .product(
                    name: "OSLogHandler",
                    package: "swift-log-oslog",
                    condition: .when(platforms: [.iOS, .macOS, .visionOS], traits: ["Diagnostics"])
                ),
            ],
            swiftSettings: upcomingSwiftSettings
        ),
        .testTarget(
            name: "SwiftBlocksTests",
            dependencies: [
                "SwiftBlocks",
                .product(name: "OrderedCollections", package: "swift-collections"),
                .product(
                    name: "XcodeProjectFormat",
                    package: "xcode-project-format",
                    condition: .when(traits: ["XcodeExport"])
                ),
                .product(
                    name: "Configuration",
                    package: "swift-configuration",
                    condition: .when(traits: ["Configuration"])
                ),
            ],
            swiftSettings: upcomingSwiftSettings
        ),
    ],
    swiftLanguageModes: [.v6]
)
