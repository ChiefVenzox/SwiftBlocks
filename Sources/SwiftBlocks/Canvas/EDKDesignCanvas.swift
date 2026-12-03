#if canImport(SwiftUI)
import SwiftUI

public struct EDKDesignCanvas: View {
    @Environment(\.edkTheme) private var theme
    @State private var store: EDKDesignCanvasStore

    private let palette: [EDKPaletteItem]

    public init(
        store: EDKDesignCanvasStore = EDKDesignCanvasStore.sample(),
        palette: [EDKPaletteItem] = EDKPaletteItem.basic
    ) {
        self._store = State(initialValue: store)
        self.palette = palette
    }

    public var body: some View {
        GeometryReader { proxy in
            if proxy.size.width < 640 {
                compactBody
            } else {
                regularBody
            }
        }
        .background(theme.colors.canvas)
    }

    private var regularBody: some View {
        ViewThatFits {
            HStack(spacing: 0) {
                EDKComponentPalette(items: palette) { item in
                    store.add(item)
                }
                .frame(width: 186)
                Divider()
                editorBody
            }

            VStack(spacing: 0) {
                EDKComponentPalette(items: palette) { item in
                    store.add(item)
                }
                .frame(height: 96)
                Divider()
                editorBody
            }
        }
    }

    private var compactBody: some View {
        VStack(spacing: 0) {
            EDKCompactComponentPalette(items: palette) { item in
                store.add(item)
            }
            .frame(height: 72)
            Divider()
            canvasBody
        }
    }

    private var editorBody: some View {
        HStack(spacing: 0) {
            canvasBody
            Divider()
            EDKCanvasInspector(store: store)
                .frame(width: 248)
        }
    }

    private var canvasBody: some View {
        GeometryReader { proxy in
            let scale = min(
                proxy.size.width / store.document.canvasWidth,
                proxy.size.height / store.document.canvasHeight
            )

            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.white)
                    .shadow(color: .black.opacity(0.08), radius: 20, y: 10)
                    .overlay(alignment: .topLeading) {
                        EDKCanvasGrid(step: CGFloat(store.gridStep))
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    }
                    .frame(width: store.document.canvasWidth, height: store.document.canvasHeight)
                    .scaleEffect(scale, anchor: .center)

                ZStack(alignment: .topLeading) {
                    ForEach(store.document.nodes) { node in
                        EDKCanvasNodeView(
                            node: node,
                            isSelected: node.id == store.selectedNodeID,
                            canvasSize: store.document.canvasSize,
                            onSelect: { store.select(node.id) },
                            onInteractionBegan: { store.recordSnapshot() },
                            onFrameChange: { store.updateFrame(id: node.id, frame: $0) }
                        )
                    }
                }
                .frame(width: store.document.canvasWidth, height: store.document.canvasHeight)
                .scaleEffect(scale, anchor: .center)
                .dropDestination(for: EDKPaletteItem.self) { items, location in
                    guard let item = items.first else { return false }
                    let canvasPoint = canvasPoint(from: location, in: proxy.size, scale: scale)
                    store.add(item, at: canvasPoint)
                    return true
                }
                .dropDestination(for: EDKCraftedBlock.self) { blocks, location in
                    guard let block = blocks.first else { return false }
                    let canvasPoint = canvasPoint(from: location, in: proxy.size, scale: scale)
                    store.add(block, at: canvasPoint)
                    return true
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                store.select(nil)
            }
        }
    }

    private func canvasPoint(from location: CGPoint, in containerSize: CGSize, scale: Double) -> CGPoint {
        let canvasOrigin = CGPoint(
            x: (containerSize.width - store.document.canvasWidth * scale) / 2,
            y: (containerSize.height - store.document.canvasHeight * scale) / 2
        )
        return CGPoint(
            x: (location.x - canvasOrigin.x) / scale,
            y: (location.y - canvasOrigin.y) / scale
        )
    }
}

public struct EDKCompactComponentPalette: View {
    @Environment(\.edkTheme) private var theme

    private let items: [EDKPaletteItem]
    private let onSelectItem: ((EDKPaletteItem) -> Void)?

    public init(
        items: [EDKPaletteItem] = EDKPaletteItem.basic,
        onSelectItem: ((EDKPaletteItem) -> Void)? = nil
    ) {
        self.items = items
        self.onSelectItem = onSelectItem
    }

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: theme.spacing.xs) {
                ForEach(items) { item in
                    VStack(spacing: 5) {
                        Image(systemName: item.kind.symbolName)
                            .font(.system(size: 15, weight: .semibold))
                        Text(item.kind.paletteTitle)
                            .font(.system(size: 10, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                    }
                    .foregroundStyle(item.variant.foreground(in: theme))
                    .frame(width: 72, height: 52)
                    .edkSurfaceBackground(
                        variant: item.variant,
                        cornerRadius: theme.radii.sm,
                        isInteractive: true,
                        theme: theme
                    )
                    .onTapGesture {
                        onSelectItem?(item)
                    }
                    .draggable(item)
                    .accessibilityLabel("Add \(item.kind.paletteTitle)")
                    .accessibilityHint("Drag onto canvas or tap to insert \(item.kind.paletteTitle)")
                }
            }
            .padding(.horizontal, theme.spacing.sm)
            .padding(.vertical, theme.spacing.xs)
        }
        .background(.regularMaterial)
    }
}

public struct EDKComponentPalette: View {
    @Environment(\.edkTheme) private var theme

    private let items: [EDKPaletteItem]
    private let onSelectItem: ((EDKPaletteItem) -> Void)?

    public init(
        items: [EDKPaletteItem] = EDKPaletteItem.basic,
        onSelectItem: ((EDKPaletteItem) -> Void)? = nil
    ) {
        self.items = items
        self.onSelectItem = onSelectItem
    }

    public var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: theme.spacing.xs) {
                ForEach(items) { item in
                    HStack(spacing: theme.spacing.xs) {
                        Image(systemName: item.kind.symbolName)
                            .frame(width: 26)
                        Text(item.kind.paletteTitle)
                            .font(.system(size: 13, weight: .semibold))
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(item.variant.foreground(in: theme))
                    .padding(.horizontal, theme.spacing.sm)
                    .padding(.vertical, theme.spacing.xs)
                    .edkSurfaceBackground(
                        variant: item.variant,
                        cornerRadius: theme.radii.sm,
                        isInteractive: true,
                        theme: theme
                    )
                    .onTapGesture {
                        onSelectItem?(item)
                    }
                    .draggable(item)
                    .accessibilityLabel("Add \(item.kind.paletteTitle)")
                    .accessibilityHint("Drag onto canvas or tap to insert \(item.kind.paletteTitle)")
                }
            }
            .padding(theme.spacing.sm)
        }
        .background(.regularMaterial)
    }
}

private struct EDKCanvasNodeView: View {
    @Environment(\.edkTheme) private var theme

    let node: EDKDesignNode
    let isSelected: Bool
    let canvasSize: CGSize
    let onSelect: () -> Void
    let onInteractionBegan: () -> Void
    let onFrameChange: (EDKDesignFrame) -> Void

    @State private var moveStartFrame: EDKDesignFrame?
    @State private var resizeStartFrame: EDKDesignFrame?

    var body: some View {
        renderedNode
            .frame(width: node.frame.width, height: node.frame.height)
            .overlay {
                RoundedRectangle(cornerRadius: max(8, CGFloat(node.style.cornerRadius)), style: .continuous)
                    .stroke(isSelected ? theme.colors.primary : .clear, lineWidth: 2)
            }
            .overlay(alignment: .bottomTrailing) {
                if isSelected {
                    resizeHandle
                        .offset(x: 8, y: 8)
                }
            }
            .offset(x: node.frame.x, y: node.frame.y)
            .contentShape(Rectangle())
            .onTapGesture(perform: onSelect)
            .gesture(moveGesture)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(node.kind.paletteTitle): \(node.content.title)")
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var renderedNode: some View {
        switch node.kind {
        case .button:
            EDKButton(node.content.title, style: node.style) {}
                .disabled(true)
        case .text:
            Text(node.content.title)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(node.style.variant == .glass ? theme.colors.dark : node.style.variant.background(in: theme))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: node.style.horizontalAlignment.swiftUIAlignment)
                .padding(.horizontal, theme.spacing.sm)
                .opacity(node.style.opacity)
        case .card:
            EDKSurface(style: node.style) {
                VStack(alignment: node.style.horizontalAlignment.stackAlignment, spacing: theme.spacing.xs) {
                    Text(node.content.title)
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                    Text(node.content.subtitle.isEmpty ? "Drop components nearby and resize live." : node.content.subtitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
        case .badge:
            EDKBadge(
                node.content.title,
                symbolName: node.content.symbolName.isEmpty ? "sparkles" : node.content.symbolName,
                style: node.style
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: node.style.horizontalAlignment.swiftUIAlignment)
        case .input:
            EDKInputField(
                node.content.title,
                placeholder: node.content.placeholder.isEmpty ? "Enter value..." : node.content.placeholder,
                symbolName: node.content.symbolName,
                text: .constant(""),
                style: node.style
            )
            .disabled(true)
        case .alert:
            EDKAlert(
                title: node.content.title,
                message: node.content.subtitle.isEmpty ? "Inline semantic alert." : node.content.subtitle,
                symbolName: node.content.symbolName.isEmpty ? "info.circle.fill" : node.content.symbolName,
                style: node.style
            )
        case .segmentedControl:
            EDKSegmentedControl(
                segments: node.content.segments.isEmpty ? ["Overview", "Activity", "Settings"] : node.content.segments,
                selection: .constant(0),
                style: node.style
            )
            .disabled(true)
        case .toolbar:
            EDKToolbar(
                items: node.content.segments.isEmpty ? ["Craft", "Align", "Share"] : node.content.segments,
                style: node.style
            )
            .disabled(true)
        case .toggle:
            EDKSurface(style: node.style) {
                HStack {
                    if !node.content.symbolName.isEmpty {
                        Image(systemName: node.content.symbolName)
                            .foregroundStyle(theme.colors.primary)
                    }
                    Text(node.content.title)
                        .font(.system(size: 14, weight: .semibold))
                    Spacer()
                    Image(systemName: node.content.isOn ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(node.content.isOn ? theme.colors.success : .secondary)
                }
            }
        case .divider:
            VStack {
                Spacer()
                Rectangle()
                    .fill(theme.colors.stroke)
                    .frame(height: 1.5)
                Spacer()
            }
            .opacity(node.style.opacity)
        case .hStack:
            HStack(spacing: theme.spacing.xs) {
                previewChip("A")
                previewChip("B")
                previewChip("C")
            }
            .padding(theme.spacing.sm)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(theme.colors.light, in: RoundedRectangle(cornerRadius: CGFloat(node.style.cornerRadius), style: .continuous))
        case .vStack:
            VStack(spacing: theme.spacing.xs) {
                previewChip("One")
                previewChip("Two")
            }
            .padding(theme.spacing.sm)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(theme.colors.light, in: RoundedRectangle(cornerRadius: CGFloat(node.style.cornerRadius), style: .continuous))
        case .spacer:
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(theme.colors.stroke.opacity(0.7))
                .overlay {
                    Text("Spacer")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(theme.colors.secondary)
                }
        }
    }

    private func previewChip(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .frame(maxWidth: .infinity, minHeight: 28)
            .background(.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(theme.colors.stroke, lineWidth: 1)
            }
    }

    private var resizeHandle: some View {
        Image(systemName: "arrow.down.right.and.arrow.up.left")
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: 22, height: 22)
            .background(theme.colors.primary, in: Circle())
            .shadow(color: .black.opacity(0.14), radius: 6, y: 2)
            .highPriorityGesture(resizeGesture)
            .accessibilityLabel("Resize")
    }

    private var moveGesture: some Gesture {
        DragGesture(minimumDistance: 2)
            .onChanged { value in
                if moveStartFrame == nil {
                    moveStartFrame = node.frame
                    onSelect()
                    onInteractionBegan()
                }
                guard let moveStartFrame else { return }
                let nextFrame = moveStartFrame
                    .movedBy(x: Double(value.translation.width), y: Double(value.translation.height))
                    .clamped(to: canvasSize)
                onFrameChange(nextFrame)
            }
            .onEnded { _ in
                moveStartFrame = nil
            }
    }

    private var resizeGesture: some Gesture {
        DragGesture(minimumDistance: 2)
            .onChanged { value in
                if resizeStartFrame == nil {
                    resizeStartFrame = node.frame
                    onSelect()
                    onInteractionBegan()
                }
                guard let resizeStartFrame else { return }
                let nextFrame = resizeStartFrame
                    .resizedBy(
                        width: Double(value.translation.width),
                        height: Double(value.translation.height),
                        minimumSize: CGSize(width: 44, height: 20)
                    )
                    .clamped(to: canvasSize)
                onFrameChange(nextFrame)
            }
            .onEnded { _ in
                resizeStartFrame = nil
            }
    }
}

public struct EDKCanvasInspector: View {
    @Environment(\.edkTheme) private var theme
    @Bindable var store: EDKDesignCanvasStore

    public init(store: EDKDesignCanvasStore) {
        self.store = store
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Inspector")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                    Spacer()
                    Button {
                        store.undo()
                    } label: {
                        Image(systemName: "arrow.uturn.backward")
                    }
                    .disabled(!store.canUndo)
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .accessibilityLabel("Undo")

                    Button {
                        store.redo()
                    } label: {
                        Image(systemName: "arrow.uturn.forward")
                    }
                    .disabled(!store.canRedo)
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .accessibilityLabel("Redo")
                }

                Toggle("Snap to Grid", isOn: $store.snapToGrid)
                    .font(.caption.weight(.semibold))

                Divider()

                if let selectedNode = store.selectedNode {
                    HStack {
                        Label(selectedNode.kind.paletteTitle, systemImage: selectedNode.kind.symbolName)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("\(Int(selectedNode.frame.width))×\(Int(selectedNode.frame.height))")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Title")
                            .font(.caption.weight(.semibold))
                        TextField("Title", text: titleBinding(for: selectedNode))
                            .textFieldStyle(.roundedBorder)

                        if selectedNode.kind == .card || selectedNode.kind == .alert {
                            Text("Subtitle")
                                .font(.caption.weight(.semibold))
                            TextField("Subtitle", text: subtitleBinding(for: selectedNode))
                                .textFieldStyle(.roundedBorder)
                        }
                    }

                    Text("Variant")
                        .font(.caption.weight(.semibold))
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 6)], spacing: 6) {
                        ForEach(EDKVariant.allCases) { variant in
                            let isActive = selectedNode.style.variant == variant
                            Button(variant.rawValue.capitalized) {
                                store.updateStyle(id: selectedNode.id) { style in
                                    style.variant = variant
                                }
                            }
                            .buttonStyle(.bordered)
                            .tint(isActive ? theme.colors.primary : nil)
                            .controlSize(.small)
                            .accessibilityAddTraits(isActive ? .isSelected : [])
                        }
                    }

                    if selectedNode.style.variant == .glass {
                        Toggle("Liquid Glass Tint", isOn: glassTintBinding(for: selectedNode))
                            .font(.caption.weight(.semibold))
                    }

                    Text("Size")
                        .font(.caption.weight(.semibold))
                    Picker("Size", selection: sizeBinding(for: selectedNode)) {
                        ForEach(EDKComponentSize.allCases) { size in
                            Text(size.rawValue.capitalized).tag(size)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text("Alignment")
                        .font(.caption.weight(.semibold))
                    Picker("Alignment", selection: alignmentBinding(for: selectedNode)) {
                        ForEach(EDKHorizontalAlignment.allCases) { align in
                            Text(align.rawValue.capitalized).tag(align)
                        }
                    }
                    .pickerStyle(.segmented)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Corner Radius")
                                .font(.caption.weight(.semibold))
                            Spacer()
                            Text("\(Int(selectedNode.style.cornerRadius))")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: radiusBinding(for: selectedNode), in: 0...36, step: 1)
                    }

                    Divider()

                    HStack(spacing: 6) {
                        Button {
                            store.sendSelectedBackward()
                        } label: {
                            Image(systemName: "square.2.layers.3d.bottom.filled")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .accessibilityLabel("Send Backward")

                        Button {
                            store.bringSelectedForward()
                        } label: {
                            Image(systemName: "square.2.layers.3d.top.filled")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .accessibilityLabel("Bring Forward")

                        Button {
                            _ = store.duplicateSelectedNode()
                        } label: {
                            Image(systemName: "plus.square.on.square")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .accessibilityLabel("Duplicate")

                        Spacer()

                        Button(role: .destructive) {
                            store.removeSelectedNode()
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .accessibilityLabel("Delete")
                    }
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "hand.tap")
                            .font(.system(size: 24))
                            .foregroundStyle(theme.colors.stroke)
                        Text("Select a component")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
                }
            }
            .padding(14)
        }
        .background(.regularMaterial)
    }

    private func titleBinding(for node: EDKDesignNode) -> Binding<String> {
        Binding(
            get: { store.selectedNode?.content.title ?? node.content.title },
            set: { newValue in
                store.updateContent(id: node.id) { $0.title = newValue }
            }
        )
    }

    private func subtitleBinding(for node: EDKDesignNode) -> Binding<String> {
        Binding(
            get: { store.selectedNode?.content.subtitle ?? node.content.subtitle },
            set: { newValue in
                store.updateContent(id: node.id) { $0.subtitle = newValue }
            }
        )
    }

    private func sizeBinding(for node: EDKDesignNode) -> Binding<EDKComponentSize> {
        Binding(
            get: { store.selectedNode?.style.size ?? node.style.size },
            set: { newValue in
                store.updateStyle(id: node.id) { $0.size = newValue }
            }
        )
    }

    private func alignmentBinding(for node: EDKDesignNode) -> Binding<EDKHorizontalAlignment> {
        Binding(
            get: { store.selectedNode?.style.horizontalAlignment ?? node.style.horizontalAlignment },
            set: { newValue in
                store.updateStyle(id: node.id) { $0.horizontalAlignment = newValue }
            }
        )
    }

    private func radiusBinding(for node: EDKDesignNode) -> Binding<Double> {
        Binding(
            get: { min(36, store.selectedNode?.style.cornerRadius ?? node.style.cornerRadius) },
            set: { newValue in
                store.updateStyle(id: node.id) { $0.cornerRadius = newValue }
            }
        )
    }

    private func glassTintBinding(for node: EDKDesignNode) -> Binding<Bool> {
        Binding(
            get: { store.selectedNode?.style.glassTintEnabled ?? node.style.glassTintEnabled },
            set: { newValue in
                store.updateStyle(id: node.id) { $0.glassTintEnabled = newValue }
            }
        )
    }
}

private struct EDKCanvasGrid: View {
    let step: CGFloat

    var body: some View {
        Canvas { context, size in
            let safeStep = max(4, step)
            var path = Path()

            stride(from: CGFloat(0), through: size.width, by: safeStep).forEach { x in
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
            }

            stride(from: CGFloat(0), through: size.height, by: safeStep).forEach { y in
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }

            context.stroke(path, with: .color(.gray.opacity(0.12)), lineWidth: 0.5)
        }
    }
}

#Preview("SwiftBlocks Canvas") {
    EDKDesignCanvas()
        .frame(minWidth: 900, minHeight: 680)
}
#endif
