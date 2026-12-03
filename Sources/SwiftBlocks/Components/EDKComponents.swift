#if canImport(SwiftUI)
import SwiftUI

/// Pill or rounded status tag supporting semantic variants and iOS 26 Liquid Glass.
public struct EDKBadge: View {
    @Environment(\.edkTheme) private var theme

    private let title: String
    private let symbolName: String?
    private let style: EDKComponentStyle

    public init(
        _ title: String,
        symbolName: String? = nil,
        style: EDKComponentStyle = EDKComponentStyle(variant: .info, size: .small, cornerRadius: 999)
    ) {
        self.title = title
        self.symbolName = symbolName
        self.style = style
    }

    public var body: some View {
        HStack(spacing: 5) {
            if let symbolName, !symbolName.isEmpty {
                Image(systemName: symbolName)
                    .font(.system(size: max(10, style.size.fontSize - 3), weight: .bold))
            }
            Text(title)
                .font(.system(size: max(11, style.size.fontSize - 2), weight: .semibold, design: .rounded))
                .lineLimit(1)
        }
        .foregroundStyle(style.variant.foreground(in: theme))
        .padding(.horizontal, 10 * CGFloat(style.paddingScale))
        .padding(.vertical, 5 * CGFloat(style.paddingScale))
        .edkSurfaceBackground(
            variant: style.variant,
            cornerRadius: CGFloat(style.cornerRadius),
            isInteractive: false,
            glassTintEnabled: style.glassTintEnabled,
            theme: theme
        )
        .opacity(style.opacity)
        .accessibilityElement(children: .combine)
    }
}

/// Semantic or Liquid Glass inline alert banner with icon, headline, and supporting message.
public struct EDKAlert: View {
    @Environment(\.edkTheme) private var theme

    private let title: String
    private let message: String
    private let symbolName: String
    private let style: EDKComponentStyle

    public init(
        title: String,
        message: String,
        symbolName: String = "info.circle.fill",
        style: EDKComponentStyle = EDKComponentStyle(variant: .warning, size: .medium, cornerRadius: 14)
    ) {
        self.title = title
        self.message = message
        self.symbolName = symbolName
        self.style = style
    }

    public var body: some View {
        HStack(alignment: .top, spacing: theme.spacing.sm) {
            Image(systemName: symbolName.isEmpty ? "info.circle.fill" : symbolName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(style.variant.foreground(in: theme))
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: style.size.fontSize, weight: .bold, design: .rounded))
                    .foregroundStyle(style.variant.foreground(in: theme))
                if !message.isEmpty {
                    Text(message)
                        .font(.system(size: max(12, style.size.fontSize - 3), weight: .medium))
                        .foregroundStyle(style.variant.foreground(in: theme).opacity(0.86))
                        .lineLimit(3)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(theme.spacing.sm * CGFloat(style.paddingScale))
        .edkSurfaceBackground(
            variant: style.variant,
            cornerRadius: CGFloat(style.cornerRadius),
            isInteractive: false,
            glassTintEnabled: style.glassTintEnabled,
            theme: theme
        )
        .opacity(style.opacity)
        .accessibilityElement(children: .combine)
    }
}

/// Styled input row with optional SF Symbol icon and semantic border.
public struct EDKInputField: View {
    @Environment(\.edkTheme) private var theme

    private let label: String
    private let placeholder: String
    private let symbolName: String
    @Binding private var text: String
    private let style: EDKComponentStyle

    public init(
        _ label: String,
        placeholder: String = "Enter value...",
        symbolName: String = "",
        text: Binding<String>,
        style: EDKComponentStyle = EDKComponentStyle(variant: .light, size: .medium, cornerRadius: 12)
    ) {
        self.label = label
        self.placeholder = placeholder
        self.symbolName = symbolName
        self._text = text
        self.style = style
    }

    public var body: some View {
        HStack(spacing: theme.spacing.xs) {
            if !symbolName.isEmpty {
                Image(systemName: symbolName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(theme.colors.primary)
            }

            VStack(alignment: .leading, spacing: 2) {
                if !label.isEmpty {
                    Text(label)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                TextField(placeholder, text: $text)
                    .textFieldStyle(.plain)
                    .font(.system(size: style.size.fontSize - 1, weight: .medium))
            }
        }
        .padding(.horizontal, theme.spacing.sm * CGFloat(style.paddingScale))
        .padding(.vertical, 8 * CGFloat(style.paddingScale))
        .frame(minHeight: style.size.minHeight)
        .edkSurfaceBackground(
            variant: style.variant,
            cornerRadius: CGFloat(style.cornerRadius),
            isInteractive: true,
            glassTintEnabled: style.glassTintEnabled,
            theme: theme
        )
        .overlay {
            if style.variant != .glass {
                RoundedRectangle(cornerRadius: CGFloat(style.cornerRadius), style: .continuous)
                    .stroke(theme.colors.stroke, lineWidth: 1)
            }
        }
        .opacity(style.opacity)
    }
}

/// Accessible segmented control backed by `EDKGlassGroup` (`GlassEffectContainer` on OS 26+).
public struct EDKSegmentedControl: View {
    @Environment(\.edkTheme) private var theme

    private let segments: [String]
    @Binding private var selection: Int
    private let style: EDKComponentStyle

    public init(
        segments: [String],
        selection: Binding<Int>,
        style: EDKComponentStyle = EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: 12)
    ) {
        self.segments = segments.isEmpty ? ["One", "Two"] : segments
        self._selection = selection
        self.style = style
    }

    public var body: some View {
        EDKGlassGroup(spacing: 6) {
            HStack(spacing: 4) {
                ForEach(Array(segments.enumerated()), id: \.offset) { index, title in
                    let isSelected = selection == index
                    Button {
                        withAnimation(.snappy(duration: 0.18)) {
                            selection = index
                        }
                    } label: {
                        Text(title)
                            .font(.system(size: max(12, style.size.fontSize - 3), weight: .semibold, design: .rounded))
                            .lineLimit(1)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(
                                isSelected ? theme.colors.primary : .clear,
                                in: RoundedRectangle(cornerRadius: max(6, CGFloat(style.cornerRadius) - 3), style: .continuous)
                            )
                            .foregroundStyle(isSelected ? .white : theme.colors.dark)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(4)
            .edkSurfaceBackground(
                variant: style.variant,
                cornerRadius: CGFloat(style.cornerRadius),
                isInteractive: true,
                glassTintEnabled: style.glassTintEnabled,
                theme: theme
            )
        }
        .opacity(style.opacity)
    }
}

/// Floating Liquid Glass action bar using `EDKGlassGroup` (`GlassEffectContainer` on OS 26+).
public struct EDKToolbar: View {
    @Environment(\.edkTheme) private var theme

    private let items: [String]
    private let style: EDKComponentStyle
    private let onAction: ((String) -> Void)?

    public init(
        items: [String] = ["Craft", "Align", "Share"],
        style: EDKComponentStyle = EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: 999, glassTintEnabled: true),
        onAction: ((String) -> Void)? = nil
    ) {
        self.items = items.isEmpty ? ["Action"] : items
        self.style = style
        self.onAction = onAction
    }

    public var body: some View {
        EDKGlassGroup(spacing: 8) {
            HStack(spacing: theme.spacing.xs) {
                ForEach(items, id: \.self) { item in
                    Button {
                        onAction?(item)
                    } label: {
                        Text(item)
                            .font(.system(size: max(12, style.size.fontSize - 3), weight: .semibold, design: .rounded))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(style.variant.foreground(in: theme))
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .edkSurfaceBackground(
                variant: style.variant,
                cornerRadius: CGFloat(style.cornerRadius),
                isInteractive: true,
                glassTintEnabled: style.glassTintEnabled,
                theme: theme
            )
        }
        .opacity(style.opacity)
    }
}
#endif
