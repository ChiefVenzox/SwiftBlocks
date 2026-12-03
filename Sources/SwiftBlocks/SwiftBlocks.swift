import Foundation
#if canImport(SwiftUI)
import SwiftUI
#endif

/// Package metadata and compile-time trait introspection for SwiftBlocks.
public enum SwiftBlocksInfo: Sendable {
    public static let version = "0.2.0"

    public static var enabledTraits: [String] {
        var traits: [String] = []
        #if XcodeExport
        traits.append("XcodeExport")
        #endif
        #if Configuration
        traits.append("Configuration")
        #endif
        #if Diagnostics
        traits.append("Diagnostics")
        #endif
        return traits
    }
}

#if canImport(SwiftUI)
public struct SwiftBlocksPreview: View {
    public init() {}

    public var body: some View {
        EDKDesignCanvas()
    }
}
#endif
