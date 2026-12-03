import Foundation
#if canImport(SwiftUI)
import SwiftUI
#endif

public enum SwiftBlocksWorkspaceTab: String, CaseIterable, Identifiable, Sendable {
    case blocks = "Blocks"
    case canvas = "Canvas"
    case inspector = "Inspector"
    case tokens = "Tokens"
    case templates = "Templates"
    case craft = "Craft"
    case export = "Export"

    public var id: String { rawValue }
}

#if canImport(SwiftUI)
public struct SwiftBlocksWorkspaceView: View {
    @Environment(\.edkTheme) private var environmentTheme
    @State private var activeTheme: EDKTheme?
    @State private var selectedTab: SwiftBlocksWorkspaceTab
    @State private var store: EDKDesignCanvasStore

    public init(
        selectedTab: SwiftBlocksWorkspaceTab = .craft,
        store: EDKDesignCanvasStore = EDKDesignCanvasStore.sample()
    ) {
        self._selectedTab = State(initialValue: selectedTab)
        self._store = State(initialValue: store)
    }

    private var currentTheme: EDKTheme {
        activeTheme ?? environmentTheme
    }

    public var body: some View {
        VStack(spacing: 0) {
            tabBar
            Divider()
            content
        }
        .background(currentTheme.colors.canvas)
        .edkTheme(currentTheme)
    }

    private var tabBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            EDKGlassGroup(spacing: 8) {
                HStack(spacing: 8) {
                    ForEach(SwiftBlocksWorkspaceTab.allCases) { tab in
                        let isSelected = selectedTab == tab
                        Button {
                            withAnimation(.snappy(duration: 0.2)) {
                                selectedTab = tab
                            }
                        } label: {
                            Text(tab.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(isSelected ? currentTheme.colors.primary : .clear, in: Capsule())
                                .foregroundStyle(isSelected ? .white : currentTheme.colors.dark)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    }

                    Divider()
                        .frame(height: 20)

                    Menu {
                        ForEach(EDKThemePreset.allCases) { preset in
                            Button(preset.displayName) {
                                withAnimation(.snappy(duration: 0.2)) {
                                    activeTheme = EDKTheme.theme(for: preset)
                                }
                            }
                        }
                    } label: {
                        Label(currentTheme.preset.displayName, systemImage: "paintpalette")
                            .font(.system(size: 12, weight: .semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .background(.regularMaterial)
    }

    @ViewBuilder
    private var content: some View {
        switch selectedTab {
        case .blocks:
            EDKComponentPalette { item in
                store.add(item)
                selectedTab = .canvas
            }
        case .canvas:
            EDKDesignCanvas(store: store)
        case .inspector:
            HStack(spacing: 0) {
                layerList
                    .frame(width: 240)
                Divider()
                EDKCanvasInspector(store: store)
            }
        case .tokens:
            workspacePanel("Design Tokens", systemImage: "paintpalette") {
                SwiftBlocksTokenPreview(
                    selectedPreset: currentTheme.preset,
                    onSelectPreset: { activeTheme = EDKTheme.theme(for: $0) }
                )
            }
        case .templates:
            workspacePanel("Starter Templates", systemImage: "square.grid.2x2") {
                SwiftBlocksTemplatesGrid { template in
                    store.loadDocument(template.document)
                    activeTheme = EDKTheme.theme(for: template.recommendedTheme)
                    selectedTab = .canvas
                }
            }
        case .craft:
            SwiftBlocksCraftTabView { block in
                store.add(block, at: CGPoint(x: 180, y: 180))
                selectedTab = .canvas
            }
        case .export:
            workspacePanel("Export Studio", systemImage: "square.and.arrow.up") {
                SwiftBlocksExportStudioView(document: store.document, theme: currentTheme)
            }
        }
    }

    private var layerList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Layers (\(store.document.nodes.count))")
                    .font(.headline)
                    .padding(.bottom, 4)

                ForEach(store.document.nodes) { node in
                    let isSelected = store.selectedNodeID == node.id
                    Button {
                        store.select(node.id)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: node.kind.symbolName)
                                .frame(width: 20)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(node.content.title)
                                    .font(.system(size: 13, weight: .semibold))
                                    .lineLimit(1)
                                Text(node.kind.paletteTitle)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .padding(8)
                        .background(
                            isSelected ? currentTheme.colors.primary.opacity(0.15) : .clear,
                            in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            .padding(14)
        }
        .background(.thinMaterial)
    }

    private func workspacePanel<Content: View>(
        _ title: String,
        systemImage: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Label(title, systemImage: systemImage)
                    .font(.title2.weight(.bold))
                content()
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct SwiftBlocksTokenPreview: View {
    @Environment(\.edkTheme) private var theme
    let selectedPreset: EDKThemePreset
    let onSelectPreset: (EDKThemePreset) -> Void
    @State private var copiedW3C = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Picker("Theme Preset", selection: Binding(get: { selectedPreset }, set: onSelectPreset)) {
                    ForEach(EDKThemePreset.allCases) { preset in
                        Text(preset.displayName).tag(preset)
                    }
                }
                .pickerStyle(.segmented)

                Button {
                    let json = EDKDesignTokenExporter().exportW3CTokensJSON(from: theme)
                    SwiftBlocksClipboard.copy(json)
                    copiedW3C = true
                } label: {
                    Label(copiedW3C ? "Copied Tokens" : "Copy W3C JSON", systemImage: "doc.on.doc")
                }
                .buttonStyle(.bordered)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 156), spacing: 12)], spacing: 12) {
                ForEach(Array(theme.tokens.orderedEntries), id: \.key) { name, rgba in
                    tokenCard(name.capitalized, rgba: rgba)
                }
            }
        }
    }

    private func tokenCard(_ title: String, rgba: EDKRGBA) -> some View {
        let contrast = rgba.contrastRatio(with: .white)
        return HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(rgba.swiftUIColor)
                .frame(width: 38, height: 38)
                .shadow(color: rgba.swiftUIColor.opacity(0.3), radius: 3, y: 1)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text("\(rgba.hexString) · \(String(format: "%.1f", contrast)):1")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .background(.background, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
    }
}

private struct SwiftBlocksTemplatesGrid: View {
    @Environment(\.edkTheme) private var theme
    let onApply: (EDKDesignTemplate) -> Void

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 14)], spacing: 14) {
            ForEach(EDKTemplateCatalog.all) { template in
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label(template.title, systemImage: template.symbolName)
                            .font(.headline)
                        Spacer()
                        EDKBadge("\(template.document.nodes.count) blocks")
                    }

                    Text(template.summary)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)

                    HStack {
                        Text("Theme: \(template.recommendedTheme.displayName)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button("Load into Canvas") {
                            onApply(template)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                    }
                }
                .padding(16)
                .background(.background, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(theme.colors.stroke, lineWidth: 1)
                }
            }
        }
    }
}

private enum SwiftBlocksExportFormat: String, CaseIterable, Identifiable {
    case swiftUI = "SwiftUI View"
    case xcodeProject = "Xcode project.xcproj"
    case w3cTokens = "W3C Tokens JSON"
    case documentJSON = "Document JSON"

    var id: String { rawValue }
}

private struct SwiftBlocksExportStudioView: View {
    let document: EDKDesignDocument
    let theme: EDKTheme

    @State private var format: SwiftBlocksExportFormat = .swiftUI
    @State private var layoutMode: EDKSwiftUILayoutMode = .verticalFlow
    @State private var dialect: EDKSwiftUIDialect = .swiftBlocks
    @State private var appName: String = "SwiftBlocksApp"
    @State private var didCopy = false

    private var renderedOutput: String {
        switch format {
        case .swiftUI:
            return EDKSwiftUICodeGenerator().generate(
                from: document,
                options: EDKSwiftUICodeGeneratorOptions(
                    viewName: "\(document.name)View",
                    layoutMode: layoutMode,
                    dialect: dialect,
                    themePreset: theme.preset,
                    includePreview: true
                )
            )
        case .xcodeProject:
            if let bundle = try? EDKXcodeProjectExporter().exportBundle(
                from: document,
                theme: theme,
                options: EDKXcodeProjectExportOptions(appName: appName)
            ) {
                return bundle.projectXCProjJSON
            }
            return "// Unable to serialize project.xcproj"
        case .w3cTokens:
            return EDKDesignTokenExporter().exportW3CTokensJSON(from: theme)
        case .documentJSON:
            if let data = try? document.jsonData(prettyPrinted: true) {
                return String(decoding: data, as: UTF8.self)
            }
            return "{}"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Picker("Artifact", selection: $format) {
                ForEach(SwiftBlocksExportFormat.allCases) { item in
                    Text(item.rawValue).tag(item)
                }
            }
            .pickerStyle(.segmented)

            if format == .swiftUI {
                HStack(spacing: 12) {
                    Picker("Layout", selection: $layoutMode) {
                        ForEach(EDKSwiftUILayoutMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.menu)

                    Picker("Dialect", selection: $dialect) {
                        ForEach(EDKSwiftUIDialect.allCases) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.menu)
                }
            } else if format == .xcodeProject {
                HStack(spacing: 12) {
                    Text("App Target Name")
                        .font(.caption.weight(.semibold))
                    TextField("SwiftBlocksApp", text: $appName)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 240)
                }
            }

            HStack {
                Text("\(document.nodes.count) canvas blocks · \(format.rawValue)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    SwiftBlocksClipboard.copy(renderedOutput)
                    didCopy = true
                } label: {
                    Label(didCopy ? "Copied" : "Copy Output", systemImage: "doc.on.doc")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }

            ScrollView(.horizontal) {
                Text(renderedOutput)
                    .font(.system(.caption, design: .monospaced))
                    .textSelection(.enabled)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .onChange(of: format) { _, _ in
            didCopy = false
        }
    }
}

#Preview("SwiftBlocks Workspace") {
    SwiftBlocksWorkspaceView(selectedTab: .craft)
}
#endif
