import Foundation
import OrderedCollections
#if canImport(CoreGraphics)
import CoreGraphics
#endif

public enum EDKComponentKind: String, CaseIterable, Codable, Identifiable, Sendable {
    case button
    case text
    case card
    case badge
    case input
    case alert
    case segmentedControl
    case toolbar
    case toggle
    case divider
    case hStack
    case vStack
    case spacer

    public var id: String { rawValue }

    public var defaultTitle: String {
        switch self {
        case .button: "Button"
        case .text: "Title"
        case .card: "Card"
        case .badge: "New"
        case .input: "Email"
        case .alert: "Notice"
        case .segmentedControl: "Filter"
        case .toolbar: "Actions"
        case .toggle: "Notifications"
        case .divider: "Divider"
        case .hStack: "Horizontal"
        case .vStack: "Vertical"
        case .spacer: "Spacer"
        }
    }

    public var paletteTitle: String {
        switch self {
        case .button: "Button"
        case .text: "Text"
        case .card: "Surface"
        case .badge: "Badge"
        case .input: "Input"
        case .alert: "Alert"
        case .segmentedControl: "Segments"
        case .toolbar: "Toolbar"
        case .toggle: "Toggle"
        case .divider: "Divider"
        case .hStack: "HStack"
        case .vStack: "VStack"
        case .spacer: "Spacer"
        }
    }

    public var symbolName: String {
        switch self {
        case .button: "rectangle.and.hand.point.up.left"
        case .text: "textformat"
        case .card: "rectangle.stack"
        case .badge: "capsule.fill"
        case .input: "character.cursor.ibeam"
        case .alert: "exclamationmark.bubble.fill"
        case .segmentedControl: "rectangle.split.3x1.fill"
        case .toolbar: "menubar.dock.rectangle"
        case .toggle: "switch.2"
        case .divider: "minus"
        case .hStack: "rectangle.split.3x1"
        case .vStack: "rectangle.split.1x2"
        case .spacer: "arrow.left.and.right"
        }
    }

    public var defaultSymbol: String {
        switch self {
        case .badge: "sparkles"
        case .input: "envelope"
        case .alert: "info.circle.fill"
        case .toolbar: "wand.and.stars"
        case .toggle: "bell.badge.fill"
        default: ""
        }
    }

    public var defaultFrame: EDKDesignFrame {
        switch self {
        case .button:
            EDKDesignFrame(x: 40, y: 40, width: 144, height: 48)
        case .text:
            EDKDesignFrame(x: 40, y: 40, width: 180, height: 44)
        case .card:
            EDKDesignFrame(x: 40, y: 40, width: 240, height: 150)
        case .badge:
            EDKDesignFrame(x: 40, y: 40, width: 96, height: 32)
        case .input:
            EDKDesignFrame(x: 40, y: 40, width: 280, height: 56)
        case .alert:
            EDKDesignFrame(x: 40, y: 40, width: 310, height: 84)
        case .segmentedControl:
            EDKDesignFrame(x: 40, y: 40, width: 280, height: 42)
        case .toolbar:
            EDKDesignFrame(x: 40, y: 40, width: 310, height: 54)
        case .toggle:
            EDKDesignFrame(x: 40, y: 40, width: 280, height: 52)
        case .divider:
            EDKDesignFrame(x: 40, y: 40, width: 280, height: 16)
        case .hStack, .vStack:
            EDKDesignFrame(x: 40, y: 40, width: 260, height: 118)
        case .spacer:
            EDKDesignFrame(x: 40, y: 40, width: 120, height: 40)
        }
    }
}

public struct EDKComponentContent: Codable, Equatable, Sendable {
    public var title: String
    public var subtitle: String
    public var symbolName: String
    public var placeholder: String
    public var isOn: Bool
    public var segments: [String]

    public init(
        title: String,
        subtitle: String = "",
        symbolName: String = "",
        placeholder: String = "",
        isOn: Bool = true,
        segments: [String] = []
    ) {
        self.title = title
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.placeholder = placeholder
        self.isOn = isOn
        self.segments = segments
    }

    private enum CodingKeys: String, CodingKey {
        case title
        case subtitle
        case symbolName
        case placeholder
        case isOn
        case segments
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
        let subtitle = try container.decodeIfPresent(String.self, forKey: .subtitle) ?? ""
        let symbolName = try container.decodeIfPresent(String.self, forKey: .symbolName) ?? ""
        let placeholder = try container.decodeIfPresent(String.self, forKey: .placeholder) ?? ""
        let isOn = try container.decodeIfPresent(Bool.self, forKey: .isOn) ?? true
        let segments = try container.decodeIfPresent([String].self, forKey: .segments) ?? []
        self.init(
            title: title,
            subtitle: subtitle,
            symbolName: symbolName,
            placeholder: placeholder,
            isOn: isOn,
            segments: segments
        )
    }
}

public struct EDKDesignFrame: Codable, Equatable, Sendable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    public func movedBy(x deltaX: Double, y deltaY: Double) -> EDKDesignFrame {
        EDKDesignFrame(x: x + deltaX, y: y + deltaY, width: width, height: height)
    }

    public func resizedBy(width deltaWidth: Double, height deltaHeight: Double, minimumSize: CGSize) -> EDKDesignFrame {
        EDKDesignFrame(
            x: x,
            y: y,
            width: max(Double(minimumSize.width), width + deltaWidth),
            height: max(Double(minimumSize.height), height + deltaHeight)
        )
    }

    public func snapped(to step: Double) -> EDKDesignFrame {
        guard step > 1 else { return self }
        return EDKDesignFrame(
            x: (x / step).rounded() * step,
            y: (y / step).rounded() * step,
            width: max(step, (width / step).rounded() * step),
            height: max(step, (height / step).rounded() * step)
        )
    }

    public func clamped(to canvasSize: CGSize) -> EDKDesignFrame {
        let clampedWidth = min(width, max(1, Double(canvasSize.width)))
        let clampedHeight = min(height, max(1, Double(canvasSize.height)))
        let clampedX = min(max(0, x), max(0, Double(canvasSize.width) - clampedWidth))
        let clampedY = min(max(0, y), max(0, Double(canvasSize.height) - clampedHeight))
        return EDKDesignFrame(x: clampedX, y: clampedY, width: clampedWidth, height: clampedHeight)
    }
}

public struct EDKDesignNode: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var kind: EDKComponentKind
    public var frame: EDKDesignFrame
    public var content: EDKComponentContent
    public var style: EDKComponentStyle

    public init(
        id: UUID = UUID(),
        kind: EDKComponentKind,
        frame: EDKDesignFrame? = nil,
        content: EDKComponentContent? = nil,
        style: EDKComponentStyle = EDKComponentStyle()
    ) {
        self.id = id
        self.kind = kind
        self.frame = frame ?? kind.defaultFrame
        self.content = content ?? Self.defaultContent(for: kind)
        self.style = style
    }

    public static func defaultContent(for kind: EDKComponentKind) -> EDKComponentContent {
        switch kind {
        case .input:
            EDKComponentContent(
                title: kind.defaultTitle,
                symbolName: kind.defaultSymbol,
                placeholder: "name@company.com"
            )
        case .alert:
            EDKComponentContent(
                title: kind.defaultTitle,
                subtitle: "Review semantic tokens and layout spacing before exporting.",
                symbolName: kind.defaultSymbol
            )
        case .segmentedControl:
            EDKComponentContent(
                title: kind.defaultTitle,
                segments: ["Overview", "Activity", "Settings"]
            )
        case .toolbar:
            EDKComponentContent(
                title: kind.defaultTitle,
                symbolName: kind.defaultSymbol,
                segments: ["Craft", "Align", "Share"]
            )
        case .badge, .toggle:
            EDKComponentContent(
                title: kind.defaultTitle,
                symbolName: kind.defaultSymbol
            )
        default:
            EDKComponentContent(title: kind.defaultTitle)
        }
    }
}

public struct EDKDesignDocument: Codable, Equatable, Sendable {
    public var name: String
    public var canvasWidth: Double
    public var canvasHeight: Double
    public var nodes: [EDKDesignNode]

    public init(
        name: String = "MainScreen",
        canvasWidth: Double = 390,
        canvasHeight: Double = 844,
        nodes: [EDKDesignNode] = []
    ) {
        self.name = name
        self.canvasWidth = canvasWidth
        self.canvasHeight = canvasHeight
        self.nodes = nodes
    }

    private enum CodingKeys: String, CodingKey {
        case name
        case canvasWidth
        case canvasHeight
        case nodes
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let name = try container.decodeIfPresent(String.self, forKey: .name) ?? "MainScreen"
        let canvasWidth = try container.decodeIfPresent(Double.self, forKey: .canvasWidth) ?? 390
        let canvasHeight = try container.decodeIfPresent(Double.self, forKey: .canvasHeight) ?? 844
        let nodes = try container.decodeIfPresent([EDKDesignNode].self, forKey: .nodes) ?? []
        self.init(name: name, canvasWidth: canvasWidth, canvasHeight: canvasHeight, nodes: nodes)
    }

    /// Keyed view over canvas nodes preserving exact layer z-order via `OrderedDictionary` (`apple/swift-collections`).
    public var orderedNodesByID: OrderedDictionary<EDKDesignNode.ID, EDKDesignNode> {
        var map = OrderedDictionary<EDKDesignNode.ID, EDKDesignNode>(minimumCapacity: nodes.count)
        for node in nodes {
            map[node.id] = node
        }
        return map
    }

    @discardableResult
    public mutating func addNode(_ node: EDKDesignNode, at point: CGPoint? = nil) -> EDKDesignNode.ID {
        var nextNode = node
        nextNode.id = UUID()
        if let point {
            nextNode.frame.x = Double(point.x) - nextNode.frame.width / 2
            nextNode.frame.y = Double(point.y) - nextNode.frame.height / 2
        }
        nextNode.frame = nextNode.frame.clamped(to: canvasSize)
        nodes.append(nextNode)
        return nextNode.id
    }

    @discardableResult
    public mutating func addBlock(_ block: EDKCraftedBlock, at point: CGPoint? = nil) -> [EDKDesignNode.ID] {
        let originX: Double
        let originY: Double

        if let point {
            originX = Double(point.x) - block.width / 2
            originY = Double(point.y) - block.height / 2
        } else {
            originX = 40
            originY = 40
        }

        let insertedNodes = block.nodes.map { sourceNode in
            var node = sourceNode
            node.id = UUID()
            node.frame.x += originX
            node.frame.y += originY
            node.frame = node.frame.clamped(to: canvasSize)
            return node
        }

        nodes.append(contentsOf: insertedNodes)
        return insertedNodes.map(\.id)
    }

    public mutating func updateFrame(id: EDKDesignNode.ID, frame: EDKDesignFrame) {
        guard let index = nodes.firstIndex(where: { $0.id == id }) else { return }
        nodes[index].frame = frame.clamped(to: canvasSize)
    }

    public mutating func updateStyle(id: EDKDesignNode.ID, mutate: (inout EDKComponentStyle) -> Void) {
        guard let index = nodes.firstIndex(where: { $0.id == id }) else { return }
        mutate(&nodes[index].style)
    }

    public mutating func updateContent(id: EDKDesignNode.ID, mutate: (inout EDKComponentContent) -> Void) {
        guard let index = nodes.firstIndex(where: { $0.id == id }) else { return }
        mutate(&nodes[index].content)
    }

    @discardableResult
    public mutating func duplicateNode(id: EDKDesignNode.ID, offset: CGPoint = CGPoint(x: 16, y: 16)) -> EDKDesignNode.ID? {
        guard let source = orderedNodesByID[id] else { return nil }
        var copy = source
        copy.id = UUID()
        copy.frame = source.frame
            .movedBy(x: Double(offset.x), y: Double(offset.y))
            .clamped(to: canvasSize)
        nodes.append(copy)
        return copy.id
    }

    public mutating func bringForward(id: EDKDesignNode.ID) {
        guard let index = nodes.firstIndex(where: { $0.id == id }), index < nodes.count - 1 else { return }
        nodes.swapAt(index, index + 1)
    }

    public mutating func sendBackward(id: EDKDesignNode.ID) {
        guard let index = nodes.firstIndex(where: { $0.id == id }), index > 0 else { return }
        nodes.swapAt(index, index - 1)
    }

    public mutating func removeNode(id: EDKDesignNode.ID) {
        nodes.removeAll { $0.id == id }
    }

    public var canvasSize: CGSize {
        CGSize(width: canvasWidth, height: canvasHeight)
    }

    public func jsonData(prettyPrinted: Bool = true) throws -> Data {
        let encoder = JSONEncoder()
        if prettyPrinted {
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        }
        return try encoder.encode(self)
    }

    public init(jsonData: Data) throws {
        self = try JSONDecoder().decode(EDKDesignDocument.self, from: jsonData)
    }
}
