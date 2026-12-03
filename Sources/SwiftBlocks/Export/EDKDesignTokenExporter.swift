import Foundation
import OrderedCollections

/// Deterministic W3C Design Tokens (`.tokens.json`) exporter backed by `OrderedDictionary`
/// from `apple/swift-collections`.
public struct EDKDesignTokenExporter: Sendable {
    public init() {}

    public func exportW3CTokensJSON(from theme: EDKTheme) -> String {
        var lines: [String] = [
            "{",
            "  \"$schema\": \"https://tr.designtokens.org/format/\",",
            "  \"preset\": \"\(theme.preset.rawValue)\",",
            "  \"color\": {",
        ]

        let colorEntries = Array(theme.tokens.orderedEntries)
        for (index, entry) in colorEntries.enumerated() {
            let comma = index < colorEntries.count - 1 ? "," : ""
            lines.append("    \"\(entry.key)\": { \"$type\": \"color\", \"$value\": \"\(entry.value.hexString)\" }\(comma)")
        }
        lines.append("  },")

        lines.append("  \"spacing\": {")
        let spacingEntries = Array(theme.spacing.orderedEntries)
        for (index, entry) in spacingEntries.enumerated() {
            let comma = index < spacingEntries.count - 1 ? "," : ""
            lines.append("    \"\(entry.key)\": { \"$type\": \"dimension\", \"$value\": \"\(Int(entry.value))px\" }\(comma)")
        }
        lines.append("  },")

        lines.append("  \"radius\": {")
        let radiusEntries = Array(theme.radii.orderedEntries)
        for (index, entry) in radiusEntries.enumerated() {
            let comma = index < radiusEntries.count - 1 ? "," : ""
            lines.append("    \"\(entry.key)\": { \"$type\": \"dimension\", \"$value\": \"\(Int(entry.value))px\" }\(comma)")
        }
        lines.append("  },")

        lines.append("  \"typography\": {")
        let fontEntries = Array(theme.typography.orderedEntries)
        for (index, entry) in fontEntries.enumerated() {
            let comma = index < fontEntries.count - 1 ? "," : ""
            lines.append("    \"\(entry.key)\": { \"$type\": \"dimension\", \"$value\": \"\(Int(entry.value))px\" }\(comma)")
        }
        lines.append("  }")
        lines.append("}")

        return lines.joined(separator: "\n")
    }
}
