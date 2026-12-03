# SwiftBlocks

SwiftBlocks is a Swift 6.3+ design-system and visual workspace package for building Apple-platform interfaces from composable blocks. It combines semantic design tokens, iOS 26 / macOS 26 / visionOS 26 Liquid Glass surfaces (`GlassEffectContainer` + tinted `.glassEffect`), reusable SwiftUI components, a `Deque`-backed undo/redo canvas editor, JIT Craft Skills, and an Export Studio powered by Apple's new open-source Swift ecosystem.

## Apple & Swift Ecosystem Integrations (2025–2026)

SwiftBlocks adopts modern Swift 6.3+ Package Traits (`traits:`) and integrates recent official packages from `github.com/apple` and `github.com/swiftlang`:

| Package / Capability | Integration in SwiftBlocks |
| --- | --- |
| [`apple/xcode-project-format`](https://github.com/apple/xcode-project-format) (`XcodeExport` trait) | Generates, pretty-prints, and round-trip validates Xcode's modern JSON-based `project.xcproj` (`XCSchema.Project`) bundles directly from `EDKDesignDocument`. |
| [`apple/swift-configuration`](https://github.com/apple/swift-configuration) (`Configuration` trait) | Layered `EDKWorkspaceConfiguration` reading theme presets, custom hex overrides, grid steps, and history limits from `ConfigReader` (`InMemoryProvider`, `EnvironmentVariablesProvider`). |
| [`apple/foundation-models-utilities`](https://github.com/apple/foundation-models-utilities) + `FoundationModels` | JIT `EDKCraftSkill` & `@Observable` thread-safe `EDKSkillActivations` (`Synchronization.Mutex` + `OrderedSet`), outside-in `EDKTranscriptPipeline` (`droppingCompletedToolCalls`, `rollingWindow`, `summarizeHistory`), on-device `FoundationModels`, and `EDKChatCompletionsEndpoint` (`/v1/chat/completions`) with deterministic local fallback. |
| [`apple/swift-log-oslog`](https://github.com/apple/swift-log-oslog) + [`apple/swift-log`](https://github.com/apple/swift-log) (`Diagnostics` trait) | Privacy-aware `EDKDiagnostics` using `Sensitivity` (`.sensitive` / `.public`), `RedactionLogHandler`, and Darwin `OSLogHandler` so user prompts are automatically redacted (`<redacted>`) in logs. |
| [`apple/swift-collections`](https://github.com/apple/swift-collections) | Bounded O(1) `Deque` undo/redo history (`EDKDocumentHistory`) and canonical `OrderedDictionary` / `OrderedSet` token & z-order registries. |

## What is inside

- **Themes & Tokens (`EDKTheme`, `EDKRGBA`)**: Four built-in presets (`.bootstrap`, `.appleHIG`, `.liquidGlass`, `.midnight`), WCAG 2.1 contrast ratio helpers, and W3C Design Tokens (`.tokens.json`) export.
- **Components**: `EDKButton`, `EDKSurface`, `EDKBadge`, `EDKAlert`, `EDKInputField`, `EDKSegmentedControl`, `EDKToolbar`, and `EDKGlassGroup` (`GlassEffectContainer` on OS 26+ with material fallbacks).
- **Canvas & History (`EDKDesignCanvas`, `EDKDesignCanvasStore`)**: Drag-and-drop placement, grid snapping, layer z-ordering, duplication, full content/style inspector, and `Deque`-powered undo/redo.
- **Craft (`SwiftBlocksCraftTabView`, `EDKAutoCraftCoordinator`)**: Deterministic local SwiftUI component generation enriched by toggleable JIT Craft Skills (`liquid-glass`, `accessibility-first`, `apple-hig`, `compact-mobile`), plus optional on-device `FoundationModels` or local `/v1/chat/completions` runtimes.
- **Export Studio (`EDKSwiftUICodeGenerator`, `EDKXcodeProjectExporter`, `EDKDesignTokenExporter`)**: Export Vertical Flow or Canvas Coordinate SwiftUI code, verified Xcode `project.xcproj` JSON manifests, W3C Design Tokens, or Codable document JSON.
- **Cross-Platform Core**: Models, themes, token exporters, Craft generators, `XcodeProjectFormat` exporters, `Configuration` readers, and the Swift Testing (`@Suite` / `@Test`) suite build and pass on both Apple platforms and Linux.

## Package usage

Add this repository in Xcode with **File > Add Package Dependencies...** or in `Package.swift`:

```swift
dependencies: [
    .package(
        url: "https://github.com/ChiefVenzox/SwiftBlocks.git",
        from: "0.2.0",
        traits: [.defaults] // XcodeExport, Configuration, Diagnostics
    )
]
```

Open the full workspace in a SwiftUI preview:

```swift
import SwiftUI
import SwiftBlocks

#Preview {
    SwiftBlocksWorkspaceView()
}
```

Use components directly in an app:

```swift
EDKButton("Continue", style: EDKComponentStyle(variant: .primary)) {
    // action
}

EDKBadge("Liquid Glass", symbolName: "sparkles")

EDKAlert(
    title: "Privacy Redaction Active",
    message: "Sensitive prompt metadata is redacted automatically."
)

EDKSurface(style: EDKComponentStyle(variant: .glass, cornerRadius: 18, glassTintEnabled: true)) {
    Text("Live Liquid Glass surface")
}
```

Export an Xcode `project.xcproj` bundle programmatically:

```swift
let exporter = EDKXcodeProjectExporter()
let bundle = try exporter.exportBundle(
    from: EDKTemplateCatalog.liquidGlassDashboard.document,
    theme: .liquidGlass,
    options: EDKXcodeProjectExportOptions(appName: "GlassDashboard")
)
print(bundle.projectXCProjJSON)
```

## Workspace Tabs

- **Blocks** — Browse and insert/drag 14 SwiftBlocks palette components.
- **Canvas** — Place, move, snap to grid, resize, and inspect blocks live.
- **Inspector** — Manage the ordered layer stack, edit titles/subtitles, variants, alignment, radii, Liquid Glass tinting, and undo/redo.
- **Tokens** — Switch live between Bootstrap, Apple HIG, Liquid Glass, and Midnight themes, check WCAG contrast ratios, and copy W3C Design Tokens JSON.
- **Templates** — Load multi-block starter layouts (*Onboarding Flow*, *Liquid Glass Dashboard*, *Settings & Privacy*, *Pro Studio Paywall*) with one click.
- **Craft** — Generate SwiftUI components with toggleable JIT Craft Skills (`EDKSkillActivations`).
- **Export** — Export native SwiftUI views, validated Xcode `project.xcproj` manifests, W3C Design Tokens, and Document JSON.

## Xcode Library

SwiftBlocks publishes ready-to-drag items to Xcode's `+` Library:
`SwiftBlocks Workspace`, `SwiftBlocks Button`, `SwiftBlocks Badge`, `SwiftBlocks Alert`, `SwiftBlocks Glass Toolbar`, `SwiftBlocks Glass Card`, `SwiftBlocks Canvas`, and `SwiftBlocks Auto Craft`.

## Wiki

- [`Home`](docs/wiki/Home.md)
- [`Getting Started`](docs/wiki/Getting-Started.md)
- [`Architecture`](docs/wiki/Architecture.md)
- [`Roadmap`](docs/wiki/Roadmap.md)
