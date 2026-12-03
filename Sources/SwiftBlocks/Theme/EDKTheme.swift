import Foundation
import OrderedCollections
#if canImport(SwiftUI)
import SwiftUI
#endif

public enum EDKThemePreset: String, CaseIterable, Codable, Identifiable, Sendable {
    case bootstrap
    case appleHIG
    case liquidGlass
    case midnight

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .bootstrap: "Bootstrap"
        case .appleHIG: "Apple HIG"
        case .liquidGlass: "Liquid Glass"
        case .midnight: "Midnight Studio"
        }
    }
}

/// Deterministic, cross-platform semantic color tokens backed by `OrderedDictionary`
/// from `apple/swift-collections`.
public struct EDKColorTokens: Codable, Equatable, Sendable {
    public var primary: EDKRGBA
    public var secondary: EDKRGBA
    public var success: EDKRGBA
    public var danger: EDKRGBA
    public var warning: EDKRGBA
    public var info: EDKRGBA
    public var light: EDKRGBA
    public var dark: EDKRGBA
    public var canvas: EDKRGBA
    public var stroke: EDKRGBA

    public init(
        primary: EDKRGBA,
        secondary: EDKRGBA,
        success: EDKRGBA,
        danger: EDKRGBA,
        warning: EDKRGBA,
        info: EDKRGBA,
        light: EDKRGBA,
        dark: EDKRGBA,
        canvas: EDKRGBA,
        stroke: EDKRGBA
    ) {
        self.primary = primary
        self.secondary = secondary
        self.success = success
        self.danger = danger
        self.warning = warning
        self.info = info
        self.light = light
        self.dark = dark
        self.canvas = canvas
        self.stroke = stroke
    }

    /// Preserves canonical semantic insertion order for W3C Design Token export and UI grids.
    public var orderedEntries: OrderedDictionary<String, EDKRGBA> {
        [
            "primary": primary,
            "secondary": secondary,
            "success": success,
            "danger": danger,
            "warning": warning,
            "info": info,
            "light": light,
            "dark": dark,
            "canvas": canvas,
            "stroke": stroke,
        ]
    }

    public static let bootstrap = EDKColorTokens(
        primary: EDKRGBA(red: 0.05, green: 0.36, blue: 0.94),
        secondary: EDKRGBA(red: 0.42, green: 0.46, blue: 0.50),
        success: EDKRGBA(red: 0.10, green: 0.52, blue: 0.32),
        danger: EDKRGBA(red: 0.86, green: 0.20, blue: 0.27),
        warning: EDKRGBA(red: 1.00, green: 0.76, blue: 0.03),
        info: EDKRGBA(red: 0.05, green: 0.64, blue: 0.74),
        light: EDKRGBA(red: 0.97, green: 0.98, blue: 0.99),
        dark: EDKRGBA(red: 0.13, green: 0.15, blue: 0.18),
        canvas: EDKRGBA(red: 0.96, green: 0.97, blue: 0.98),
        stroke: EDKRGBA(red: 0.82, green: 0.85, blue: 0.89)
    )

    public static let appleHIG = EDKColorTokens(
        primary: EDKRGBA(red: 0.00, green: 0.48, blue: 1.00),
        secondary: EDKRGBA(red: 0.56, green: 0.56, blue: 0.58),
        success: EDKRGBA(red: 0.20, green: 0.78, blue: 0.35),
        danger: EDKRGBA(red: 1.00, green: 0.23, blue: 0.19),
        warning: EDKRGBA(red: 1.00, green: 0.58, blue: 0.00),
        info: EDKRGBA(red: 0.35, green: 0.78, blue: 0.98),
        light: EDKRGBA(red: 0.95, green: 0.95, blue: 0.97),
        dark: EDKRGBA(red: 0.11, green: 0.11, blue: 0.12),
        canvas: EDKRGBA(red: 0.95, green: 0.95, blue: 0.97),
        stroke: EDKRGBA(red: 0.78, green: 0.78, blue: 0.80)
    )

    public static let liquidGlass = EDKColorTokens(
        primary: EDKRGBA(red: 0.16, green: 0.52, blue: 0.98),
        secondary: EDKRGBA(red: 0.45, green: 0.53, blue: 0.66),
        success: EDKRGBA(red: 0.12, green: 0.76, blue: 0.54),
        danger: EDKRGBA(red: 0.95, green: 0.27, blue: 0.42),
        warning: EDKRGBA(red: 0.98, green: 0.72, blue: 0.18),
        info: EDKRGBA(red: 0.24, green: 0.74, blue: 0.96),
        light: EDKRGBA(red: 0.96, green: 0.98, blue: 1.00, alpha: 0.88),
        dark: EDKRGBA(red: 0.09, green: 0.13, blue: 0.20),
        canvas: EDKRGBA(red: 0.93, green: 0.96, blue: 1.00),
        stroke: EDKRGBA(red: 0.76, green: 0.84, blue: 0.94, alpha: 0.72)
    )

    public static let midnight = EDKColorTokens(
        primary: EDKRGBA(red: 0.38, green: 0.62, blue: 1.00),
        secondary: EDKRGBA(red: 0.58, green: 0.63, blue: 0.72),
        success: EDKRGBA(red: 0.20, green: 0.83, blue: 0.60),
        danger: EDKRGBA(red: 0.97, green: 0.44, blue: 0.44),
        warning: EDKRGBA(red: 0.98, green: 0.75, blue: 0.14),
        info: EDKRGBA(red: 0.22, green: 0.74, blue: 0.97),
        light: EDKRGBA(red: 0.18, green: 0.21, blue: 0.28),
        dark: EDKRGBA(red: 0.94, green: 0.96, blue: 0.99),
        canvas: EDKRGBA(red: 0.08, green: 0.10, blue: 0.15),
        stroke: EDKRGBA(red: 0.26, green: 0.31, blue: 0.40)
    )

    public static func tokens(for preset: EDKThemePreset) -> EDKColorTokens {
        switch preset {
        case .bootstrap: .bootstrap
        case .appleHIG: .appleHIG
        case .liquidGlass: .liquidGlass
        case .midnight: .midnight
        }
    }
}

public struct EDKSpacingScale: Codable, Equatable, Sendable {
    public var xxs: CGFloat
    public var xs: CGFloat
    public var sm: CGFloat
    public var md: CGFloat
    public var lg: CGFloat
    public var xl: CGFloat
    public var xxl: CGFloat

    public init(
        xxs: CGFloat = 4,
        xs: CGFloat = 8,
        sm: CGFloat = 12,
        md: CGFloat = 16,
        lg: CGFloat = 24,
        xl: CGFloat = 32,
        xxl: CGFloat = 48
    ) {
        self.xxs = xxs
        self.xs = xs
        self.sm = sm
        self.md = md
        self.lg = lg
        self.xl = xl
        self.xxl = xxl
    }

    public var orderedEntries: OrderedDictionary<String, Double> {
        [
            "xxs": Double(xxs),
            "xs": Double(xs),
            "sm": Double(sm),
            "md": Double(md),
            "lg": Double(lg),
            "xl": Double(xl),
            "xxl": Double(xxl),
        ]
    }

    public static let `default` = EDKSpacingScale()
}

public struct EDKRadiusScale: Codable, Equatable, Sendable {
    public var sm: CGFloat
    public var md: CGFloat
    public var lg: CGFloat
    public var pill: CGFloat

    public init(sm: CGFloat = 6, md: CGFloat = 8, lg: CGFloat = 14, pill: CGFloat = 999) {
        self.sm = sm
        self.md = md
        self.lg = lg
        self.pill = pill
    }

    public var orderedEntries: OrderedDictionary<String, Double> {
        [
            "sm": Double(sm),
            "md": Double(md),
            "lg": Double(lg),
            "pill": Double(pill),
        ]
    }

    public static let `default` = EDKRadiusScale()
}

public struct EDKTypographyScale: Codable, Equatable, Sendable {
    public var caption: CGFloat
    public var body: CGFloat
    public var title: CGFloat
    public var display: CGFloat

    public init(caption: CGFloat = 12, body: CGFloat = 16, title: CGFloat = 22, display: CGFloat = 34) {
        self.caption = caption
        self.body = body
        self.title = title
        self.display = display
    }

    public var orderedEntries: OrderedDictionary<String, Double> {
        [
            "caption": Double(caption),
            "body": Double(body),
            "title": Double(title),
            "display": Double(display),
        ]
    }

    public static let `default` = EDKTypographyScale()
}

#if canImport(SwiftUI)
public struct EDKColorPalette: @unchecked Sendable {
    public var primary: Color
    public var secondary: Color
    public var success: Color
    public var danger: Color
    public var warning: Color
    public var info: Color
    public var light: Color
    public var dark: Color
    public var canvas: Color
    public var stroke: Color

    public init(
        primary: Color,
        secondary: Color,
        success: Color,
        danger: Color,
        warning: Color,
        info: Color,
        light: Color,
        dark: Color,
        canvas: Color,
        stroke: Color
    ) {
        self.primary = primary
        self.secondary = secondary
        self.success = success
        self.danger = danger
        self.warning = warning
        self.info = info
        self.light = light
        self.dark = dark
        self.canvas = canvas
        self.stroke = stroke
    }

    public init(tokens: EDKColorTokens) {
        self.init(
            primary: tokens.primary.swiftUIColor,
            secondary: tokens.secondary.swiftUIColor,
            success: tokens.success.swiftUIColor,
            danger: tokens.danger.swiftUIColor,
            warning: tokens.warning.swiftUIColor,
            info: tokens.info.swiftUIColor,
            light: tokens.light.swiftUIColor,
            dark: tokens.dark.swiftUIColor,
            canvas: tokens.canvas.swiftUIColor,
            stroke: tokens.stroke.swiftUIColor
        )
    }

    public static let bootstrap = EDKColorPalette(tokens: .bootstrap)
    public static let appleHIG = EDKColorPalette(tokens: .appleHIG)
    public static let liquidGlass = EDKColorPalette(tokens: .liquidGlass)
    public static let midnight = EDKColorPalette(tokens: .midnight)
}
#endif

public struct EDKTheme: @unchecked Sendable {
    public var preset: EDKThemePreset
    public var tokens: EDKColorTokens
    public var spacing: EDKSpacingScale
    public var radii: EDKRadiusScale
    public var typography: EDKTypographyScale

    #if canImport(SwiftUI)
    public var colors: EDKColorPalette

    public init(
        preset: EDKThemePreset = .bootstrap,
        tokens: EDKColorTokens? = nil,
        colors: EDKColorPalette? = nil,
        spacing: EDKSpacingScale = .default,
        radii: EDKRadiusScale = .default,
        typography: EDKTypographyScale = .default
    ) {
        let resolvedTokens = tokens ?? EDKColorTokens.tokens(for: preset)
        self.preset = preset
        self.tokens = resolvedTokens
        self.colors = colors ?? EDKColorPalette(tokens: resolvedTokens)
        self.spacing = spacing
        self.radii = radii
        self.typography = typography
    }
    #else
    public init(
        preset: EDKThemePreset = .bootstrap,
        tokens: EDKColorTokens? = nil,
        spacing: EDKSpacingScale = .default,
        radii: EDKRadiusScale = .default,
        typography: EDKTypographyScale = .default
    ) {
        self.preset = preset
        self.tokens = tokens ?? EDKColorTokens.tokens(for: preset)
        self.spacing = spacing
        self.radii = radii
        self.typography = typography
    }
    #endif

    public static let bootstrap = EDKTheme(preset: .bootstrap)
    public static let appleHIG = EDKTheme(preset: .appleHIG, radii: EDKRadiusScale(sm: 8, md: 12, lg: 18, pill: 999))
    public static let liquidGlass = EDKTheme(preset: .liquidGlass, radii: EDKRadiusScale(sm: 12, md: 18, lg: 24, pill: 999))
    public static let midnight = EDKTheme(preset: .midnight, radii: EDKRadiusScale(sm: 8, md: 12, lg: 16, pill: 999))

    public static func theme(for preset: EDKThemePreset) -> EDKTheme {
        switch preset {
        case .bootstrap: .bootstrap
        case .appleHIG: .appleHIG
        case .liquidGlass: .liquidGlass
        case .midnight: .midnight
        }
    }
}

#if canImport(SwiftUI)
private struct EDKThemeKey: EnvironmentKey {
    static let defaultValue = EDKTheme.bootstrap
}

public extension EnvironmentValues {
    var edkTheme: EDKTheme {
        get { self[EDKThemeKey.self] }
        set { self[EDKThemeKey.self] = newValue }
    }
}

public extension View {
    func edkTheme(_ theme: EDKTheme) -> some View {
        environment(\.edkTheme, theme)
    }
}
#endif
