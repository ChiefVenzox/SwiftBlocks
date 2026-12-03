import Foundation
#if canImport(SwiftUI)
import SwiftUI
#endif

public enum EDKVariant: String, CaseIterable, Codable, Identifiable, Sendable {
    case primary
    case secondary
    case success
    case danger
    case warning
    case info
    case light
    case dark
    case glass

    public var id: String { rawValue }

    public func rgbaBackground(in theme: EDKTheme) -> EDKRGBA {
        switch self {
        case .primary: theme.tokens.primary
        case .secondary: theme.tokens.secondary
        case .success: theme.tokens.success
        case .danger: theme.tokens.danger
        case .warning: theme.tokens.warning
        case .info: theme.tokens.info
        case .light: theme.tokens.light
        case .dark: theme.tokens.dark
        case .glass: .clear
        }
    }

    public func rgbaForeground(in theme: EDKTheme) -> EDKRGBA {
        switch self {
        case .warning, .light, .glass:
            theme.tokens.dark
        default:
            .white
        }
    }

    #if canImport(SwiftUI)
    public func background(in theme: EDKTheme) -> Color {
        switch self {
        case .primary: theme.colors.primary
        case .secondary: theme.colors.secondary
        case .success: theme.colors.success
        case .danger: theme.colors.danger
        case .warning: theme.colors.warning
        case .info: theme.colors.info
        case .light: theme.colors.light
        case .dark: theme.colors.dark
        case .glass: .clear
        }
    }

    public func foreground(in theme: EDKTheme) -> Color {
        switch self {
        case .warning, .light, .glass:
            theme.colors.dark
        default:
            .white
        }
    }
    #endif
}

public enum EDKComponentSize: String, CaseIterable, Codable, Identifiable, Sendable {
    case small
    case medium
    case large

    public var id: String { rawValue }

    public var horizontalPadding: CGFloat {
        switch self {
        case .small: 12
        case .medium: 16
        case .large: 22
        }
    }

    public var verticalPadding: CGFloat {
        switch self {
        case .small: 7
        case .medium: 10
        case .large: 14
        }
    }

    public var minHeight: CGFloat {
        switch self {
        case .small: 32
        case .medium: 40
        case .large: 52
        }
    }

    public var fontSize: CGFloat {
        switch self {
        case .small: 14
        case .medium: 16
        case .large: 18
        }
    }
}

public enum EDKHorizontalAlignment: String, CaseIterable, Codable, Identifiable, Sendable {
    case leading
    case center
    case trailing

    public var id: String { rawValue }

    #if canImport(SwiftUI)
    public var swiftUIAlignment: Alignment {
        switch self {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }

    public var stackAlignment: HorizontalAlignment {
        switch self {
        case .leading: .leading
        case .center: .center
        case .trailing: .trailing
        }
    }
    #endif
}

public struct EDKComponentStyle: Codable, Equatable, Sendable {
    public var variant: EDKVariant
    public var size: EDKComponentSize
    public var cornerRadius: Double
    public var horizontalAlignment: EDKHorizontalAlignment
    public var paddingScale: Double
    public var opacity: Double
    public var glassTintEnabled: Bool

    public init(
        variant: EDKVariant = .primary,
        size: EDKComponentSize = .medium,
        cornerRadius: Double = 8,
        horizontalAlignment: EDKHorizontalAlignment = .leading,
        paddingScale: Double = 1.0,
        opacity: Double = 1.0,
        glassTintEnabled: Bool = false
    ) {
        self.variant = variant
        self.size = size
        self.cornerRadius = cornerRadius
        self.horizontalAlignment = horizontalAlignment
        self.paddingScale = max(0.25, min(2.5, paddingScale))
        self.opacity = max(0.1, min(1.0, opacity))
        self.glassTintEnabled = glassTintEnabled
    }

    private enum CodingKeys: String, CodingKey {
        case variant
        case size
        case cornerRadius
        case horizontalAlignment
        case paddingScale
        case opacity
        case glassTintEnabled
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let variant = try container.decodeIfPresent(EDKVariant.self, forKey: .variant) ?? .primary
        let size = try container.decodeIfPresent(EDKComponentSize.self, forKey: .size) ?? .medium
        let cornerRadius = try container.decodeIfPresent(Double.self, forKey: .cornerRadius) ?? 8
        let alignment = try container.decodeIfPresent(EDKHorizontalAlignment.self, forKey: .horizontalAlignment) ?? .leading
        let paddingScale = try container.decodeIfPresent(Double.self, forKey: .paddingScale) ?? 1.0
        let opacity = try container.decodeIfPresent(Double.self, forKey: .opacity) ?? 1.0
        let glassTintEnabled = try container.decodeIfPresent(Bool.self, forKey: .glassTintEnabled) ?? false
        self.init(
            variant: variant,
            size: size,
            cornerRadius: cornerRadius,
            horizontalAlignment: alignment,
            paddingScale: paddingScale,
            opacity: opacity,
            glassTintEnabled: glassTintEnabled
        )
    }
}

#if canImport(SwiftUI)
/// Wraps grouped controls in an iOS 26 / macOS 26 `GlassEffectContainer`
/// so adjacent Liquid Glass surfaces blend and morph smoothly, falling back gracefully on visionOS and earlier OS releases.
public struct EDKGlassGroup<Content: View>: View {
    private let spacing: CGFloat
    private let content: Content

    public init(spacing: CGFloat = 12, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        #if !os(visionOS)
        if #available(iOS 26.0, macOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                content
            }
        } else {
            content
        }
        #else
        content
        #endif
    }
}

private struct EDKSurfaceBackgroundModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    let variant: EDKVariant
    let cornerRadius: CGFloat
    let isInteractive: Bool
    let glassTintEnabled: Bool
    let theme: EDKTheme

    func body(content: Content) -> some View {
        if variant == .glass {
            if reduceTransparency {
                content
                    .background(theme.colors.light, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(theme.colors.stroke, lineWidth: 1)
                    }
            } else {
                #if os(visionOS)
                content
                    .glassBackgroundEffect(in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                #else
                if #available(iOS 26.0, macOS 26.0, *) {
                    let baseGlass = glassTintEnabled
                        ? Glass.regular.tint(theme.colors.primary.opacity(0.24))
                        : Glass.regular
                    if isInteractive {
                        content.glassEffect(baseGlass.interactive(), in: .rect(cornerRadius: cornerRadius))
                    } else {
                        content.glassEffect(baseGlass, in: .rect(cornerRadius: cornerRadius))
                    }
                } else {
                    content
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                                .stroke(theme.colors.stroke.opacity(0.75), lineWidth: 1)
                        }
                }
                #endif
            }
        } else {
            content.background(variant.background(in: theme), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        }
    }
}

extension View {
    func edkSurfaceBackground(
        variant: EDKVariant,
        cornerRadius: CGFloat,
        isInteractive: Bool,
        glassTintEnabled: Bool = false,
        theme: EDKTheme
    ) -> some View {
        modifier(
            EDKSurfaceBackgroundModifier(
                variant: variant,
                cornerRadius: cornerRadius,
                isInteractive: isInteractive,
                glassTintEnabled: glassTintEnabled,
                theme: theme
            )
        )
    }
}
#endif
