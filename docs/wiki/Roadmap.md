# Roadmap

## Completed in 0.2.0

- [x] Generate SwiftUI code from `EDKDesignDocument` (`EDKSwiftUICodeGenerator`)
- [x] Export and validate Xcode `project.xcproj` manifests via `apple/xcode-project-format`
- [x] Export W3C Design Tokens JSON via `OrderedCollections` (`EDKDesignTokenExporter`)
- [x] Expand Craft with JIT `EDKCraftSkill` & `@Observable` `EDKSkillActivations`, `FoundationModels`, and Chat Completions support
- [x] Add title/subtitle editing, alignment, radius, Liquid Glass tint, and layer z-ordering in `EDKCanvasInspector`
- [x] Add `Deque`-backed Undo / Redo history (`EDKDocumentHistory`)
- [x] Add base components: `EDKInputField`, `EDKBadge`, `EDKAlert`, `EDKSegmentedControl`, `EDKToolbar`, toggle, and divider
- [x] Add starter `EDKTemplateCatalog` presets and layered `apple/swift-configuration` support
- [x] Add privacy-aware structured logging via `apple/swift-log-oslog` (`SensitivityAttribute`)

## Medium term

- True nested `HStack` / `VStack` child node trees on the interactive canvas
- Multi-screen navigation flows inside a single `EDKDesignDocument` workspace
- Visual snapshot regression tests for rendered SwiftUI views on iOS & macOS

## Long term

- Bi-directional SwiftUI AST round-tripping with `swift-syntax`
- Companion macOS / iPadOS app wrapping `SwiftBlocksWorkspaceView` with live file-system sync
- Figma / Apple Creator Studio document import experiments
