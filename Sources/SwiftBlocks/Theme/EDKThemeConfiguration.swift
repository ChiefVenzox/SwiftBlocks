import Foundation
#if Configuration && canImport(Configuration)
public import Configuration
#endif

/// Workspace, canvas, Craft, and theme settings resolved either directly or through
/// `apple/swift-configuration`'s hierarchical `ConfigReader`.
public struct EDKWorkspaceConfiguration: Equatable, Sendable {
    public var themePreset: EDKThemePreset
    public var primaryHexOverride: String?
    public var canvasWidth: Double
    public var canvasHeight: Double
    public var gridStep: Double
    public var historyLimit: Int
    public var defaultCraftStyleRawValue: String
    public var redactPromptsInLogs: Bool

    public init(
        themePreset: EDKThemePreset = .bootstrap,
        primaryHexOverride: String? = nil,
        canvasWidth: Double = 390,
        canvasHeight: Double = 844,
        gridStep: Double = 16,
        historyLimit: Int = 50,
        defaultCraftStyleRawValue: String = "Minimal",
        redactPromptsInLogs: Bool = true
    ) {
        self.themePreset = themePreset
        self.primaryHexOverride = primaryHexOverride
        self.canvasWidth = max(120, canvasWidth)
        self.canvasHeight = max(120, canvasHeight)
        self.gridStep = max(4, gridStep)
        self.historyLimit = max(1, historyLimit)
        self.defaultCraftStyleRawValue = defaultCraftStyleRawValue
        self.redactPromptsInLogs = redactPromptsInLogs
    }

    public static let `default` = EDKWorkspaceConfiguration()

    public func makeTheme() -> EDKTheme {
        var base = EDKTheme.theme(for: themePreset)
        if let primaryHexOverride, let customPrimary = EDKRGBA(hex: primaryHexOverride) {
            base.tokens.primary = customPrimary
            #if canImport(SwiftUI)
            base.colors.primary = customPrimary.swiftUIColor
            #endif
        }
        return base
    }
}

#if Configuration && canImport(Configuration)
public extension EDKWorkspaceConfiguration {
    /// Reads `swiftblocks.*` keys from an Apple `Configuration.ConfigReader` with sensible fallbacks.
    init(reader: ConfigReader) {
        let presetString = reader.string(forKey: "swiftblocks.theme.preset", default: EDKThemePreset.bootstrap.rawValue)
        let preset = EDKThemePreset(rawValue: presetString) ?? .bootstrap
        let primaryHex = reader.string(forKey: "swiftblocks.theme.primaryHex")
        let width = reader.double(forKey: "swiftblocks.canvas.width", default: 390)
        let height = reader.double(forKey: "swiftblocks.canvas.height", default: 844)
        let gridStep = reader.double(forKey: "swiftblocks.canvas.gridStep", default: 16)
        let historyLimit = reader.int(forKey: "swiftblocks.canvas.historyLimit", default: 50)
        let craftStyle = reader.string(forKey: "swiftblocks.craft.defaultStyle", default: "Minimal")
        let redactPrompts = reader.bool(forKey: "swiftblocks.diagnostics.redactPrompts", default: true)

        self.init(
            themePreset: preset,
            primaryHexOverride: primaryHex,
            canvasWidth: width,
            canvasHeight: height,
            gridStep: gridStep,
            historyLimit: historyLimit,
            defaultCraftStyleRawValue: craftStyle,
            redactPromptsInLogs: redactPrompts
        )
    }

    /// Resolves configuration from explicit in-memory overrides layered above process environment variables
    /// (`SWIFTBLOCKS_THEME_PRESET`, `SWIFTBLOCKS_CANVAS_WIDTH`, etc.).
    static func resolved(
        overrides: [AbsoluteConfigKey: ConfigValue] = [:],
        includeEnvironment: Bool = true
    ) -> EDKWorkspaceConfiguration {
        let memoryProvider = InMemoryProvider(name: "swiftblocks-overrides", values: overrides)
        if includeEnvironment {
            let reader = ConfigReader(providers: [
                memoryProvider,
                EnvironmentVariablesProvider(),
            ])
            return EDKWorkspaceConfiguration(reader: reader)
        } else {
            let reader = ConfigReader(provider: memoryProvider)
            return EDKWorkspaceConfiguration(reader: reader)
        }
    }
}
#endif
