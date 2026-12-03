import Foundation

public struct EDKDesignTemplate: Identifiable, Equatable, Sendable {
    public var id: String
    public var title: String
    public var summary: String
    public var symbolName: String
    public var recommendedTheme: EDKThemePreset
    public var document: EDKDesignDocument

    public init(
        id: String,
        title: String,
        summary: String,
        symbolName: String,
        recommendedTheme: EDKThemePreset,
        document: EDKDesignDocument
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.symbolName = symbolName
        self.recommendedTheme = recommendedTheme
        self.document = document
    }
}

public enum EDKTemplateCatalog: Sendable {
    public static let all: [EDKDesignTemplate] = [
        onboarding,
        liquidGlassDashboard,
        iOSSettings,
        proPaywall,
    ]

    public static let onboarding = EDKDesignTemplate(
        id: "onboarding",
        title: "Onboarding Flow",
        summary: "Hero badge, Liquid Glass value card, email sign-up field, and primary CTA.",
        symbolName: "sparkles.rectangle.stack",
        recommendedTheme: .liquidGlass,
        document: EDKDesignDocument(
            name: "OnboardingScreen",
            nodes: [
                EDKDesignNode(
                    kind: .badge,
                    frame: EDKDesignFrame(x: 28, y: 44, width: 124, height: 30),
                    content: EDKComponentContent(title: "SwiftBlocks 2", symbolName: "sparkles"),
                    style: EDKComponentStyle(variant: .info, size: .small, cornerRadius: 999)
                ),
                EDKDesignNode(
                    kind: .text,
                    frame: EDKDesignFrame(x: 28, y: 86, width: 334, height: 48),
                    content: EDKComponentContent(title: "Design Native UI Faster"),
                    style: EDKComponentStyle(variant: .dark, size: .large, cornerRadius: 8)
                ),
                EDKDesignNode(
                    kind: .card,
                    frame: EDKDesignFrame(x: 28, y: 148, width: 334, height: 146),
                    content: EDKComponentContent(
                        title: "Liquid Glass Ready",
                        subtitle: "Compose reusable blocks, preview semantic tokens, and export Xcode .xcproj bundles."
                    ),
                    style: EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: 20, glassTintEnabled: true)
                ),
                EDKDesignNode(
                    kind: .input,
                    frame: EDKDesignFrame(x: 28, y: 312, width: 334, height: 54),
                    content: EDKComponentContent(title: "Work Email", symbolName: "envelope", placeholder: "developer@team.app"),
                    style: EDKComponentStyle(variant: .light, size: .medium, cornerRadius: 12)
                ),
                EDKDesignNode(
                    kind: .button,
                    frame: EDKDesignFrame(x: 28, y: 384, width: 334, height: 52),
                    content: EDKComponentContent(title: "Continue"),
                    style: EDKComponentStyle(variant: .primary, size: .large, cornerRadius: 14)
                ),
            ]
        )
    )

    public static let liquidGlassDashboard = EDKDesignTemplate(
        id: "dashboard",
        title: "Liquid Glass Dashboard",
        summary: "Segmented switcher, KPI surfaces, status alert, and floating glass toolbar.",
        symbolName: "chart.bar.xaxis",
        recommendedTheme: .liquidGlass,
        document: EDKDesignDocument(
            name: "DashboardScreen",
            nodes: [
                EDKDesignNode(
                    kind: .text,
                    frame: EDKDesignFrame(x: 24, y: 36, width: 260, height: 42),
                    content: EDKComponentContent(title: "Overview"),
                    style: EDKComponentStyle(variant: .dark, size: .large, cornerRadius: 8)
                ),
                EDKDesignNode(
                    kind: .segmentedControl,
                    frame: EDKDesignFrame(x: 24, y: 90, width: 342, height: 42),
                    content: EDKComponentContent(title: "Period", segments: ["Today", "7 Days", "30 Days"]),
                    style: EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: 12, glassTintEnabled: true)
                ),
                EDKDesignNode(
                    kind: .card,
                    frame: EDKDesignFrame(x: 24, y: 148, width: 342, height: 132),
                    content: EDKComponentContent(
                        title: "98.4% Build Health",
                        subtitle: "Swift 6 strict concurrency & Xcode .xcproj validation passing."
                    ),
                    style: EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: 18, glassTintEnabled: true)
                ),
                EDKDesignNode(
                    kind: .alert,
                    frame: EDKDesignFrame(x: 24, y: 296, width: 342, height: 84),
                    content: EDKComponentContent(
                        title: "Privacy Redaction Active",
                        subtitle: "Sensitive prompt metadata is redacted automatically via OSLogHandler.",
                        symbolName: "lock.shield.fill"
                    ),
                    style: EDKComponentStyle(variant: .info, size: .small, cornerRadius: 14)
                ),
                EDKDesignNode(
                    kind: .toolbar,
                    frame: EDKDesignFrame(x: 38, y: 740, width: 314, height: 54),
                    content: EDKComponentContent(title: "Dock", segments: ["Craft", "Tokens", "Export"]),
                    style: EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: 999, glassTintEnabled: true)
                ),
            ]
        )
    )

    public static let iOSSettings = EDKDesignTemplate(
        id: "settings",
        title: "Settings & Privacy",
        summary: "Apple HIG toggles, account input row, and destructive reset control.",
        symbolName: "gearshape.2.fill",
        recommendedTheme: .appleHIG,
        document: EDKDesignDocument(
            name: "SettingsScreen",
            nodes: [
                EDKDesignNode(
                    kind: .text,
                    frame: EDKDesignFrame(x: 24, y: 40, width: 260, height: 42),
                    content: EDKComponentContent(title: "Settings"),
                    style: EDKComponentStyle(variant: .dark, size: .large, cornerRadius: 8)
                ),
                EDKDesignNode(
                    kind: .toggle,
                    frame: EDKDesignFrame(x: 24, y: 98, width: 342, height: 54),
                    content: EDKComponentContent(title: "On-Device Foundation Models", symbolName: "apple.intelligence"),
                    style: EDKComponentStyle(variant: .light, size: .medium, cornerRadius: 12)
                ),
                EDKDesignNode(
                    kind: .toggle,
                    frame: EDKDesignFrame(x: 24, y: 164, width: 342, height: 54),
                    content: EDKComponentContent(title: "Redact Sensitive Logs", symbolName: "eye.slash.fill"),
                    style: EDKComponentStyle(variant: .light, size: .medium, cornerRadius: 12)
                ),
                EDKDesignNode(
                    kind: .divider,
                    frame: EDKDesignFrame(x: 24, y: 232, width: 342, height: 16),
                    content: EDKComponentContent(title: "Divider"),
                    style: EDKComponentStyle(variant: .secondary, size: .small, cornerRadius: 2)
                ),
                EDKDesignNode(
                    kind: .button,
                    frame: EDKDesignFrame(x: 24, y: 264, width: 200, height: 46),
                    content: EDKComponentContent(title: "Reset Workspace"),
                    style: EDKComponentStyle(variant: .danger, size: .medium, cornerRadius: 12)
                ),
            ]
        )
    )

    public static let proPaywall = EDKDesignTemplate(
        id: "paywall",
        title: "Pro Studio Paywall",
        summary: "Badge callout, glass plan surface, and dual action buttons.",
        symbolName: "crown.fill",
        recommendedTheme: .midnight,
        document: EDKDesignDocument(
            name: "PaywallScreen",
            nodes: [
                EDKDesignNode(
                    kind: .badge,
                    frame: EDKDesignFrame(x: 28, y: 48, width: 118, height: 30),
                    content: EDKComponentContent(title: "Studio Pro", symbolName: "star.fill"),
                    style: EDKComponentStyle(variant: .warning, size: .small, cornerRadius: 999)
                ),
                EDKDesignNode(
                    kind: .card,
                    frame: EDKDesignFrame(x: 28, y: 94, width: 334, height: 176),
                    content: EDKComponentContent(
                        title: "Unlock Full Xcode Export",
                        subtitle: "Generate verified project.xcproj bundles, W3C tokens, and custom Craft skills."
                    ),
                    style: EDKComponentStyle(variant: .glass, size: .large, cornerRadius: 22, glassTintEnabled: true)
                ),
                EDKDesignNode(
                    kind: .button,
                    frame: EDKDesignFrame(x: 28, y: 290, width: 334, height: 52),
                    content: EDKComponentContent(title: "Start 14-Day Free Trial"),
                    style: EDKComponentStyle(variant: .success, size: .large, cornerRadius: 14)
                ),
            ]
        )
    )
}
