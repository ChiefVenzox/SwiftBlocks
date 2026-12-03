# Getting Started

## Install

In Xcode, choose **File > Add Package Dependencies...** and enter:

```text
https://github.com/ChiefVenzox/SwiftBlocks.git
```

Or add SwiftBlocks to `Package.swift` (with optional SwiftPM Package Traits):

```swift
dependencies: [
    .package(
        url: "https://github.com/ChiefVenzox/SwiftBlocks.git",
        from: "0.2.0",
        traits: [.defaults] // XcodeExport, Configuration, Diagnostics
    )
]
```

## Open the Workspace

```swift
import SwiftUI
import SwiftBlocks

#Preview {
    SwiftBlocksWorkspaceView()
}
```

The workspace provides seven integrated tabs: **Blocks**, **Canvas**, **Inspector**, **Tokens**, **Templates**, **Craft**, and **Export**.

## Craft with JIT Skills

In the **Craft** tab, toggle skills such as `liquid-glass`, `accessibility-first`, `apple-hig`, and `compact-mobile` (`EDKSkillActivations`) to enrich generated SwiftUI code and canvas blocks automatically—fully offline by default, or connected to on-device `FoundationModels` / local Chat Completions servers.

## Export SwiftUI & Xcode `.xcproj` Bundles

Switch to the **Export** tab (or call `EDKXcodeProjectExporter` / `EDKSwiftUICodeGenerator` in code) to export:

1. **SwiftUI View** (`Vertical Flow` or `Canvas Coordinates`, `SwiftBlocks SDK` or `Standalone SwiftUI`)
2. **Xcode `project.xcproj`** validated through Apple's `XcodeProjectFormat` (`XCSchema.Project`)
3. **W3C Design Tokens JSON** (`.tokens.json`)
4. **Codable Document JSON**

## Configure via `apple/swift-configuration`

```swift
import Configuration
import SwiftBlocks

let config = EDKWorkspaceConfiguration.resolved()
let theme = config.makeTheme()
```

## Xcode Library Items

Open Xcode's Library (`+`) and search for `SwiftBlocks`:

- `SwiftBlocks Workspace`
- `SwiftBlocks Button`
- `SwiftBlocks Badge`
- `SwiftBlocks Alert`
- `SwiftBlocks Glass Toolbar`
- `SwiftBlocks Glass Card`
- `SwiftBlocks Canvas`
- `SwiftBlocks Auto Craft`
