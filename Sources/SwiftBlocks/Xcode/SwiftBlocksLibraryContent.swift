#if canImport(DeveloperToolsSupport) && canImport(SwiftUI)
@preconcurrency import DeveloperToolsSupport
import SwiftUI

struct SwiftBlocksLibraryContent: LibraryContentProvider {
    var views: [LibraryItem] {
        [
            LibraryItem(
                MainActor.assumeIsolated {
                    SwiftBlocksWorkspaceView()
                },
                title: "SwiftBlocks Workspace",
                category: .other
            ),
            LibraryItem(
                MainActor.assumeIsolated {
                    EDKButton("Continue", style: EDKComponentStyle(variant: .primary, size: .medium, cornerRadius: 8)) {}
                },
                title: "SwiftBlocks Button",
                category: .control
            ),
            LibraryItem(
                MainActor.assumeIsolated {
                    EDKBadge("Liquid Glass", symbolName: "sparkles")
                },
                title: "SwiftBlocks Badge",
                category: .control
            ),
            LibraryItem(
                MainActor.assumeIsolated {
                    EDKAlert(title: "Notice", message: "Composable semantic alert banner.")
                },
                title: "SwiftBlocks Alert",
                category: .other
            ),
            LibraryItem(
                MainActor.assumeIsolated {
                    EDKToolbar(items: ["Craft", "Inspect", "Export"])
                },
                title: "SwiftBlocks Glass Toolbar",
                category: .control
            ),
            LibraryItem(
                MainActor.assumeIsolated {
                    EDKSurface(style: EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: 14)) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Glass Card")
                                .font(.headline)
                            Text("Editable SwiftBlocks surface")
                                .font(.subheadline)
                        }
                    }
                },
                title: "SwiftBlocks Glass Card",
                category: .other
            ),
            LibraryItem(
                MainActor.assumeIsolated {
                    EDKDesignCanvas()
                },
                title: "SwiftBlocks Canvas",
                category: .layout
            ),
            LibraryItem(
                MainActor.assumeIsolated {
                    SwiftBlocksCraftWindow()
                },
                title: "SwiftBlocks Auto Craft",
                category: .other
            ),
        ]
    }
}
#endif
