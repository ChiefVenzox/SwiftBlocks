import Foundation
#if XcodeExport && canImport(XcodeProjectFormat)
public import XcodeProjectFormat
#endif

public struct EDKXcodeProjectExportOptions: Equatable, Sendable {
    public var appName: String
    public var bundleIdentifierPrefix: String
    public var organizationName: String
    public var swiftBlocksRepositoryURL: String
    public var swiftBlocksMinimumVersion: String
    public var enabledPackageTraits: [String]
    public var deploymentTargetiOS: String
    public var deploymentTargetMacOS: String

    public init(
        appName: String = "SwiftBlocksApp",
        bundleIdentifierPrefix: String = "com.example",
        organizationName: String = "SwiftBlocks",
        swiftBlocksRepositoryURL: String = "https://github.com/ChiefVenzox/SwiftBlocks.git",
        swiftBlocksMinimumVersion: String = "0.2.0",
        enabledPackageTraits: [String] = ["XcodeExport", "Configuration", "Diagnostics"],
        deploymentTargetiOS: String = "18.0",
        deploymentTargetMacOS: String = "15.0"
    ) {
        self.appName = EDKSwiftUICodeGeneratorOptions.sanitizedIdentifier(appName)
        self.bundleIdentifierPrefix = bundleIdentifierPrefix
        self.organizationName = organizationName
        self.swiftBlocksRepositoryURL = swiftBlocksRepositoryURL
        self.swiftBlocksMinimumVersion = swiftBlocksMinimumVersion
        self.enabledPackageTraits = enabledPackageTraits
        self.deploymentTargetiOS = deploymentTargetiOS
        self.deploymentTargetMacOS = deploymentTargetMacOS
    }
}

public struct EDKXcodeExportBundle: Equatable, Sendable {
    public var appName: String
    public var projectXCProjJSON: String
    public var appEntrySwiftSource: String
    public var screenSwiftSource: String
    public var designTokensJSON: String

    public init(
        appName: String,
        projectXCProjJSON: String,
        appEntrySwiftSource: String,
        screenSwiftSource: String,
        designTokensJSON: String
    ) {
        self.appName = appName
        self.projectXCProjJSON = projectXCProjJSON
        self.appEntrySwiftSource = appEntrySwiftSource
        self.screenSwiftSource = screenSwiftSource
        self.designTokensJSON = designTokensJSON
    }
}

/// Generates and validates modern Xcode JSON-based `project.xcproj` files using
/// Apple's `apple/xcode-project-format` (`XCSchema.Project`).
public struct EDKXcodeProjectExporter: Sendable {
    private let codeGenerator = EDKSwiftUICodeGenerator()
    private let tokenExporter = EDKDesignTokenExporter()
    private let diagnostics: EDKDiagnostics

    public init(diagnostics: EDKDiagnostics = EDKDiagnostics(category: "export")) {
        self.diagnostics = diagnostics
    }

    #if XcodeExport && canImport(XcodeProjectFormat)
    public func makeSchemaProject(options: EDKXcodeProjectExportOptions = EDKXcodeProjectExportOptions()) throws -> XCSchema.Project {
        let targetRef = XCSchema.LocalTargetReference(targetName: options.appName)
        let sourcesPath = try XCSchema.FilePath(base: .project, path: "Sources")

        let sourcesFolder = XCSchema.Folder(
            objectID: XCSchema.ObjectID("SB_SOURCES_FOLDER"),
            path: sourcesPath,
            targets: [targetRef],
            membershipExceptions: [],
            explicitFileTypes: [:],
            explicitOpaqueFolders: [],
            includeInIndex: true
        )

        let remotePackage = XCSchema.RemoteSwiftPackage(
            repositoryURL: options.swiftBlocksRepositoryURL,
            versionConstraint: .upToNextMajorVersion(options.swiftBlocksMinimumVersion)
        )
        let swiftBlocksPackage = XCSchema.SwiftPackage(
            location: .remote(remotePackage),
            traits: options.enabledPackageTraits
        )

        let productReference = XCSchema.SwiftPackageProductReference(
            objectID: XCSchema.ObjectID("SB_PKG_PRODUCT_REF"),
            package: XCSchema.SwiftPackageName(packageName: "SwiftBlocks"),
            productName: "SwiftBlocks",
            productType: .other
        )
        let productBuildFile = XCSchema.TargetBuildFile(
            objectID: XCSchema.ObjectID("SB_PKG_BUILD_FILE"),
            buildPhase: .named(kind: .frameworks, name: nil),
            properties: XCSchema.BuildFileProperties(
                platformFilters: [],
                additionalBuildFlags: nil,
                assetTags: [],
                attributes: XCSchema.BuildFileAttributes(
                    headerRole: nil,
                    machInterfaceGeneration: nil,
                    isWeak: false,
                    codeSignOnCopy: false,
                    codeGeneration: .default,
                    headerPreservation: .keep,
                    decompress: false,
                    codeGenerationVisibility: nil
                )
            )
        )

        let appTarget = XCSchema.Target.native(
            XCSchema.CommonTargetProperties(
                name: options.appName,
                objectID: XCSchema.ObjectID("SB_APP_TARGET"),
                configurationListDebugID: nil,
                dependencies: [],
                buildPhases: [
                    .sources(XCSchema.BuildPhaseProperties(objectID: nil, name: nil)),
                    .frameworks(XCSchema.BuildPhaseProperties(objectID: nil, name: nil)),
                    .resources(XCSchema.BuildPhaseProperties(objectID: nil, name: nil)),
                ],
                buildRules: [],
                specializedConfigurations: [],
                buildSettings: [
                    "PRODUCT_BUNDLE_IDENTIFIER": .string("\(options.bundleIdentifierPrefix).\(options.appName.lowercased())"),
                    "SWIFT_VERSION": .string("6.0"),
                    "IPHONEOS_DEPLOYMENT_TARGET": .string(options.deploymentTargetiOS),
                    "MACOSX_DEPLOYMENT_TARGET": .string(options.deploymentTargetMacOS),
                    "GENERATE_INFOPLIST_FILE": .string("YES"),
                ],
                product: nil,
                productTypeID: XCSchema.ProductTypeID(productTypeID: "com.apple.product-type.application"),
                testHostTarget: nil,
                legacyProvisioningStyle: .automatic,
                legacyTeamID: nil,
                lastSwiftUpdateCheck: XCSchema.MarketingVersion(major: 26, minor: 5, update: 0),
                lastSwiftMigration: nil,
                packageProductTargetMembers: [
                    XCSchema.SwiftPackageProductTargetMember(
                        packageProduct: productReference,
                        buildFile: productBuildFile
                    ),
                ]
            )
        )

        return XCSchema.Project(
            objectID: XCSchema.ObjectID("SB_ROOT_PROJECT"),
            rootGroupDebugID: nil,
            configurationListDebugID: nil,
            topLevelReferences: [.folder(sourcesFolder)],
            packages: [swiftBlocksPackage],
            configurations: [
                XCSchema.Configuration(name: XCSchema.ConfigurationName(name: "Debug"), file: nil, objectID: nil),
                XCSchema.Configuration(name: XCSchema.ConfigurationName(name: "Release"), file: nil, objectID: nil),
            ],
            buildSettings: [
                "SWIFT_STRICT_CONCURRENCY": .string("complete"),
            ],
            defaultConfigurationName: XCSchema.ConfigurationName(name: "Release"),
            targets: [appTarget],
            localizationInfo: XCSchema.ProjectLocalizationInfo(
                development: XCSchema.Language(languageID: "en"),
                supported: [XCSchema.Language(languageID: "Base")]
            ),
            requiredCapabilities: [],
            buildIndependentTargetsInParallel: true,
            lastUpgradeCheck: XCSchema.MarketingVersion(major: 26, minor: 5, update: 0),
            lastSwiftUpdateCheck: XCSchema.MarketingVersion(major: 26, minor: 5, update: 0),
            lastSwiftMigration: nil,
            organizationName: options.organizationName,
            classPrefix: nil,
            productsGroup: nil,
            importedProducts: []
        )
    }

    /// Validates and formats any `project.xcproj` JSON payload by round-tripping through `XCSchema.Project`.
    public func validateAndFormatProjectJSON(_ data: Data) throws -> Data {
        let decoded = try XCSchema.Project(jsonRepresentation: data)
        return try decoded.jsonRepresentation()
    }
    #endif

    public func exportBundle(
        from document: EDKDesignDocument,
        theme: EDKTheme = .liquidGlass,
        options: EDKXcodeProjectExportOptions = EDKXcodeProjectExportOptions()
    ) throws -> EDKXcodeExportBundle {
        let viewName = "\(EDKSwiftUICodeGeneratorOptions.sanitizedIdentifier(document.name))View"
        let screenSource = codeGenerator.generate(
            from: document,
            options: EDKSwiftUICodeGeneratorOptions(
                viewName: viewName,
                layoutMode: .verticalFlow,
                dialect: .swiftBlocks,
                themePreset: theme.preset,
                includePreview: true
            )
        )

        let appSource = """
        import SwiftUI
        import SwiftBlocks

        @main
        struct \(options.appName)App: App {
            var body: some Scene {
                WindowGroup {
                    \(viewName)()
                }
            }
        }
        """

        let tokensJSON = tokenExporter.exportW3CTokensJSON(from: theme)

        let xcprojString: String
        #if XcodeExport && canImport(XcodeProjectFormat)
        let project = try makeSchemaProject(options: options)
        let encoded = try project.jsonRepresentation()
        // Round-trip decode to guarantee reference integrity before returning.
        _ = try XCSchema.Project(jsonRepresentation: encoded)
        xcprojString = String(decoding: encoded, as: UTF8.self)
        #else
        xcprojString = """
        {
          "organization": "\(options.organizationName)",
          "default-configuration": "Release"
        }
        """
        #endif

        diagnostics.recordExport(
            format: "xcode-xcproj",
            nodeCount: document.nodes.count,
            projectName: options.appName
        )

        return EDKXcodeExportBundle(
            appName: options.appName,
            projectXCProjJSON: xcprojString,
            appEntrySwiftSource: appSource,
            screenSwiftSource: screenSource,
            designTokensJSON: tokensJSON
        )
    }
}
