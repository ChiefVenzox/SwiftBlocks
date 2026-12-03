# Changelog

## 0.2.0 - Apple & Swift 6.3+ Ecosystem Upgrade

- Adopted SwiftPM Package Traits (`XcodeExport`, `Configuration`, `Diagnostics`) and upcoming Swift 6.3 compiler features (`ExistentialAny`, `MemberImportVisibility`, `InferIsolatedConformances`)
- Added `visionOS(.v2)` platform support and cross-platform Linux build/test compatibility for core models, themes, Craft engines, configuration, diagnostics, and exporters
- Integrated [`apple/xcode-project-format`](https://github.com/apple/xcode-project-format) in `EDKXcodeProjectExporter` to generate and round-trip validate JSON-based `project.xcproj` (`XCSchema.Project`) bundles
- Integrated [`apple/swift-configuration`](https://github.com/apple/swift-configuration) in `EDKWorkspaceConfiguration` for hierarchical `ConfigReader` (`InMemoryProvider` + `EnvironmentVariablesProvider`) setup
- Integrated [`apple/swift-collections`](https://github.com/apple/swift-collections) (`Deque` bounded undo/redo `EDKDocumentHistory` and `OrderedDictionary` / `OrderedSet` token & layer ordering)
- Integrated [`apple/swift-log`](https://github.com/apple/swift-log) and [`apple/swift-log-oslog`](https://github.com/apple/swift-log-oslog) (`SensitivityAttribute`, `RedactionLogHandler`, `OSLogHandler`) in `EDKDiagnostics` for automatic prompt redaction
- Added `EDKCraftSkill`, `@Observable` `EDKSkillActivations` (`Synchronization.Mutex`), `EDKSkillsBuilder`, `EDKTranscriptPipeline` (`droppingCompletedToolCalls`, `rollingWindow`, `summarizeHistory`), `FoundationModels` runtime support, and `EDKChatCompletionsEndpoint` inspired by [`apple/foundation-models-utilities`](https://github.com/apple/foundation-models-utilities)
- Added new components: `EDKBadge`, `EDKAlert`, `EDKInputField`, `EDKSegmentedControl`, `EDKToolbar`, and `EDKGlassGroup` (`GlassEffectContainer` + tinted Liquid Glass)
- Added `EDKSwiftUICodeGenerator`, `EDKDesignTokenExporter` (W3C Design Tokens JSON), and `EDKTemplateCatalog`
- Completed interactive Workspace `Inspector`, `Tokens`, `Templates`, `Craft`, and `Export` tabs and fixed missing `theme` environment reference in `EDKCanvasInspector`

## 0.1.0 - SwiftBlocks Workspace Preview

- Added Craft tab for local SwiftUI component generation
- Added component type and style selectors
- Added deterministic local SwiftUI code generation
- Added generated component preview and code output panel
- Added Add to Canvas / Copy SwiftUI Code actions as early workspace actions
- Made `SwiftBlocksWorkspaceView` the primary package entry point
