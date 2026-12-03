# SwiftBlocks Wiki

SwiftBlocks is a Swift 6.3+ design-system and visual workspace package for building iOS, macOS, and visionOS interfaces from reusable blocks. It combines semantic tokens, Liquid Glass surfaces, reusable SwiftUI components, JIT Craft Skills, and an Export Studio powered by official Apple open-source Swift libraries.

## Core ideas

- SwiftUI-first API with cross-platform core models and exporters
- SwiftPM Package Traits (`XcodeExport`, `Configuration`, `Diagnostics`)
- Workspace-first builder (`SwiftBlocksWorkspaceView`) with `Deque`-powered undo/redo
- Semantic theme presets (`.bootstrap`, `.appleHIG`, `.liquidGlass`, `.midnight`) with WCAG contrast helpers
- OS 26 Liquid Glass (`GlassEffectContainer` + tinted `.glassEffect`) with material fallbacks
- Validated Xcode `project.xcproj` (`apple/xcode-project-format`), SwiftUI source, and W3C Design Token export

## Pages

- [Getting Started](Getting-Started.md)
- [Architecture](Architecture.md)
- [Roadmap](Roadmap.md)
