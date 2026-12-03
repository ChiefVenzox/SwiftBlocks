import Foundation

public enum EDKSwiftUILayoutMode: String, CaseIterable, Codable, Identifiable, Sendable {
    case verticalFlow = "Vertical Flow"
    case canvasCoordinates = "Canvas Coordinates"

    public var id: String { rawValue }
}

public enum EDKSwiftUIDialect: String, CaseIterable, Codable, Identifiable, Sendable {
    case swiftBlocks = "SwiftBlocks SDK"
    case standaloneSwiftUI = "Standalone SwiftUI"

    public var id: String { rawValue }
}

public struct EDKSwiftUICodeGeneratorOptions: Equatable, Sendable {
    public var viewName: String
    public var layoutMode: EDKSwiftUILayoutMode
    public var dialect: EDKSwiftUIDialect
    public var themePreset: EDKThemePreset
    public var includePreview: Bool

    public init(
        viewName: String = "GeneratedScreenView",
        layoutMode: EDKSwiftUILayoutMode = .verticalFlow,
        dialect: EDKSwiftUIDialect = .swiftBlocks,
        themePreset: EDKThemePreset = .liquidGlass,
        includePreview: Bool = true
    ) {
        self.viewName = Self.sanitizedIdentifier(viewName)
        self.layoutMode = layoutMode
        self.dialect = dialect
        self.themePreset = themePreset
        self.includePreview = includePreview
    }

    public static func sanitizedIdentifier(_ raw: String) -> String {
        let alphanumerics = raw.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) }
        let cleaned = String(String.UnicodeScalarView(alphanumerics))
        guard let first = cleaned.first else { return "GeneratedScreenView" }
        if first.isNumber {
            return "Screen\(cleaned)"
        }
        return String(first).uppercased() + String(cleaned.dropFirst())
    }
}

/// Serializes `EDKDesignDocument` layouts into idiomatic Swift 6 SwiftUI source files.
public struct EDKSwiftUICodeGenerator: Sendable {
    public init() {}

    public func generate(
        from document: EDKDesignDocument,
        options: EDKSwiftUICodeGeneratorOptions = EDKSwiftUICodeGeneratorOptions()
    ) -> String {
        var lines: [String] = ["import SwiftUI"]
        if options.dialect == .swiftBlocks {
            lines.append("import SwiftBlocks")
        }
        lines.append("")
        lines.append("public struct \(options.viewName): View {")

        let hasInputs = document.nodes.contains { $0.kind == .input }
        let hasSegments = document.nodes.contains { $0.kind == .segmentedControl }
        let hasToggles = document.nodes.contains { $0.kind == .toggle }

        if hasInputs {
            lines.append("    @State private var inputText: String = \"\"")
        }
        if hasSegments {
            lines.append("    @State private var selectedSegment: Int = 0")
        }
        if hasToggles {
            lines.append("    @State private var toggleState: Bool = true")
        }
        if hasInputs || hasSegments || hasToggles {
            lines.append("")
        }

        lines.append("    public init() {}")
        lines.append("")
        lines.append("    public var body: some View {")

        switch options.layoutMode {
        case .verticalFlow:
            let sorted = document.nodes.sorted {
                if abs($0.frame.y - $1.frame.y) > 4 {
                    return $0.frame.y < $1.frame.y
                }
                return $0.frame.x < $1.frame.x
            }
            lines.append("        ScrollView {")
            lines.append("            VStack(alignment: .leading, spacing: 16) {")
            if sorted.isEmpty {
                lines.append("                Text(\"Empty SwiftBlocks Document\")")
                lines.append("                    .foregroundStyle(.secondary)")
            } else {
                for node in sorted {
                    let snippet = renderNode(node, dialect: options.dialect, positioned: false)
                    lines.append(indent(snippet, spaces: 16))
                }
            }
            lines.append("            }")
            lines.append("            .padding(20)")
            lines.append("            .frame(maxWidth: \(Int(document.canvasWidth)), alignment: .leading)")
            lines.append("        }")
        case .canvasCoordinates:
            lines.append("        ZStack(alignment: .topLeading) {")
            for node in document.nodes {
                let snippet = renderNode(node, dialect: options.dialect, positioned: true)
                lines.append(indent(snippet, spaces: 12))
            }
            lines.append("        }")
            lines.append("        .frame(width: \(Int(document.canvasWidth)), height: \(Int(document.canvasHeight)))")
        }

        if options.dialect == .swiftBlocks {
            lines.append("        .edkTheme(.\(options.themePreset.rawValue))")
        }
        lines.append("    }")
        lines.append("}")

        if options.includePreview {
            lines.append("")
            lines.append("#Preview(\"\(escape(document.name))\") {")
            lines.append("    \(options.viewName)()")
            lines.append("}")
        }

        lines.append("")
        return lines.joined(separator: "\n")
    }

    private func renderNode(_ node: EDKDesignNode, dialect: EDKSwiftUIDialect, positioned: Bool) -> String {
        let title = escape(node.content.title)
        let subtitle = escape(node.content.subtitle)
        let symbol = escape(node.content.symbolName)
        let radius = Int(node.style.cornerRadius)
        let styleExpr = "EDKComponentStyle(variant: .\(node.style.variant.rawValue), size: .\(node.style.size.rawValue), cornerRadius: \(radius)\(node.style.glassTintEnabled ? ", glassTintEnabled: true" : ""))"

        let core: String
        switch dialect {
        case .swiftBlocks:
            switch node.kind {
            case .button:
                core = """
                EDKButton("\(title)", style: \(styleExpr)) {
                    // action
                }
                """
            case .text:
                core = """
                Text("\(title)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                """
            case .card:
                core = """
                EDKSurface(style: \(styleExpr)) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(title)")
                            .font(.headline)
                        Text("\(subtitle.isEmpty ? "Composable SwiftBlocks surface." : subtitle)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                """
            case .badge:
                core = """
                EDKBadge("\(title)", symbolName: "\(symbol.isEmpty ? "sparkles" : symbol)", style: \(styleExpr))
                """
            case .input:
                core = """
                EDKInputField("\(title)", placeholder: "\(escape(node.content.placeholder.isEmpty ? "Enter value..." : node.content.placeholder))", symbolName: "\(symbol)", text: $inputText, style: \(styleExpr))
                """
            case .alert:
                core = """
                EDKAlert(title: "\(title)", message: "\(subtitle)", symbolName: "\(symbol.isEmpty ? "info.circle.fill" : symbol)", style: \(styleExpr))
                """
            case .segmentedControl:
                let segs = (node.content.segments.isEmpty ? ["Overview", "Details"] : node.content.segments)
                    .map { "\"\(escape($0))\"" }
                    .joined(separator: ", ")
                core = """
                EDKSegmentedControl(segments: [\(segs)], selection: $selectedSegment, style: \(styleExpr))
                """
            case .toolbar:
                let items = (node.content.segments.isEmpty ? ["Craft", "Align", "Share"] : node.content.segments)
                    .map { "\"\(escape($0))\"" }
                    .joined(separator: ", ")
                core = """
                EDKToolbar(items: [\(items)], style: \(styleExpr))
                """
            case .toggle:
                core = """
                EDKSurface(style: \(styleExpr)) {
                    Toggle("\(title)", isOn: $toggleState)
                }
                """
            case .divider:
                core = "Divider()"
            case .hStack:
                core = """
                HStack(spacing: 8) {
                    Text("\(title)")
                    Spacer()
                }
                """
            case .vStack:
                core = """
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(title)")
                }
                """
            case .spacer:
                core = "Spacer(minLength: \(Int(node.frame.height)))"
            }

        case .standaloneSwiftUI:
            switch node.kind {
            case .button:
                core = """
                Button("\(title)") {
                    // action
                }
                .buttonStyle(.borderedProminent)
                """
            case .text:
                core = """
                Text("\(title)")
                    .font(.title2.bold())
                """
            case .card, .alert:
                core = """
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(title)")
                        .font(.headline)
                    Text("\(subtitle)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(16)
                \(standaloneSurfaceModifier(style: node.style))
                """
            case .badge:
                core = """
                Label("\(title)", systemImage: "\(symbol.isEmpty ? "sparkles" : symbol)")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.thinMaterial, in: Capsule())
                """
            case .input:
                core = """
                TextField("\(title)", text: $inputText)
                    .textFieldStyle(.roundedBorder)
                """
            case .segmentedControl:
                let segs = node.content.segments.isEmpty ? ["One", "Two"] : node.content.segments
                let cases = segs.enumerated().map { "Text(\"\(escape($0.element))\").tag(\($0.offset))" }.joined(separator: "\n    ")
                core = """
                Picker("\(title)", selection: $selectedSegment) {
                    \(cases)
                }
                .pickerStyle(.segmented)
                """
            case .toolbar:
                let items = node.content.segments.isEmpty ? ["Craft", "Share"] : node.content.segments
                let buttons = items.map { "Button(\"\(escape($0))\") {}" }.joined(separator: "\n    ")
                core = """
                HStack(spacing: 12) {
                    \(buttons)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                \(standaloneSurfaceModifier(style: node.style))
                """
            case .toggle:
                core = "Toggle(\"\(title)\", isOn: $toggleState)"
            case .divider:
                core = "Divider()"
            case .hStack:
                core = "HStack { Text(\"\(title)\") }"
            case .vStack:
                core = "VStack(alignment: .leading) { Text(\"\(title)\") }"
            case .spacer:
                core = "Spacer(minLength: \(Int(node.frame.height)))"
            }
        }

        guard positioned else { return core }
        return """
        \(core)
            .frame(width: \(Int(node.frame.width)), height: \(Int(node.frame.height)))
            .offset(x: \(Int(node.frame.x)), y: \(Int(node.frame.y)))
        """
    }

    private func standaloneSurfaceModifier(style: EDKComponentStyle) -> String {
        let radius = Int(style.cornerRadius)
        if style.variant == .glass {
            return ".background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: \(radius), style: .continuous))"
        }
        return ".background(.regularMaterial, in: RoundedRectangle(cornerRadius: \(radius), style: .continuous))"
    }

    private func escape(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
    }

    private func indent(_ block: String, spaces: Int) -> String {
        let pad = String(repeating: " ", count: spaces)
        return block
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { pad + $0 }
            .joined(separator: "\n")
    }
}
