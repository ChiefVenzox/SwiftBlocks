# Architecture

SwiftBlocks is structured into modular layers that compile full SwiftUI views on Apple platforms (iOS 18+, macOS 15+, visionOS 2+) while keeping the core document, token, Craft, configuration, diagnostics, and export engines cross-platform (including Linux).

## 1. Platform & Theme (`Platform/`, `Theme/`)

- `EDKRGBA` provides pure-Swift hex parsing/formatting and WCAG 2.1 luminance & contrast calculations.
- `EDKColorTokens` and `EDKTheme` expose four presets (`.bootstrap`, `.appleHIG`, `.liquidGlass`, `.midnight`) backed by `OrderedDictionary` from `apple/swift-collections`.
- `EDKGlassGroup` and `edkSurfaceBackground` adopt OS 26 `GlassEffectContainer` and tinted `.glassEffect(.regular.tint(...).interactive())` with `.ultraThinMaterial` fallbacks.
- `EDKWorkspaceConfiguration` integrates `apple/swift-configuration` (`ConfigReader`, `InMemoryProvider`, `EnvironmentVariablesProvider`) when the `Configuration` trait is enabled.

## 2. Components (`Components/`)

Production-ready SwiftUI views reading `\.edkTheme`:
- `EDKButton` & `EDKSurface`
- `EDKBadge` & `EDKAlert`
- `EDKInputField`, `EDKSegmentedControl`, & `EDKToolbar`

## 3. Canvas & History (`Canvas/`)

- `EDKDesignDocument` & `EDKDesignNode` store Codable layout state and expose `orderedNodesByID` (`OrderedDictionary`).
- `EDKDocumentHistory` uses `Deque<EDKDesignDocument>` (`apple/swift-collections`) for bounded O(1) undo/redo snapshots.
- `EDKDesignCanvasStore` (`@MainActor @Observable`) coordinates selection, grid snapping, layer z-ordering, duplication, and undo/redo.
- `EDKDesignCanvas` & `EDKCanvasInspector` provide live visual editing with VoiceOver traits.

## 4. Craft & Skills (`Craft/`)

Modeled on `apple/foundation-models-utilities` and Apple's `FoundationModels` framework:
- `EDKCraftSkill`, `@EDKSkillsBuilder`, and `EDKSkillActivations` (`ObservationRegistrar` + `Synchronization.Mutex` + `OrderedSet`) manage just-in-time design skills (`liquid-glass`, `accessibility-first`, `apple-hig`, `compact-mobile`).
- `EDKTranscriptPipeline` implements outside-in transcript compression (`droppingCompletedToolCalls`, `rollingWindow`, `summarizeHistory`).
- `EDKAutoCraftCoordinator` orchestrates on-device `FoundationModels`, optional `/v1/chat/completions` endpoints (`EDKChatCompletionsEndpoint`), and deterministic `EDKLocalAutoCraftEngine` fallback.

## 5. Export, Templates & Diagnostics (`Export/`, `Templates/`, `Diagnostics/`)

- `EDKSwiftUICodeGenerator`: Emits `Vertical Flow` (`VStack`) or `Canvas Coordinates` (`ZStack`) SwiftUI views in either `SwiftBlocks SDK` or `Standalone SwiftUI` dialects.
- `EDKXcodeProjectExporter`: Uses `apple/xcode-project-format` (`XCSchema.Project`) to build and round-trip verify JSON-based `project.xcproj` files with SwiftPM package traits.
- `EDKDesignTokenExporter`: Serializes themes into W3C Design Tokens (`.tokens.json`).
- `EDKTemplateCatalog`: Ships ready-to-load `EDKDesignDocument` starter screens.
- `EDKDiagnostics`: Uses `apple/swift-log` and `apple/swift-log-oslog` (`SensitivityAttribute`, `RedactionLogHandler`, `OSLogHandler`) to redact sensitive user prompts while preserving structured public telemetry.
