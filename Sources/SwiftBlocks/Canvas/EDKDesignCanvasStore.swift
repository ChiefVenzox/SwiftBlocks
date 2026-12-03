import Foundation
import Observation
import OrderedCollections
#if canImport(CoreGraphics)
import CoreGraphics
#endif

@MainActor
@Observable
public final class EDKDesignCanvasStore {
    public var document: EDKDesignDocument
    public var selectedNodeID: EDKDesignNode.ID?
    public var snapToGrid: Bool
    public var gridStep: Double
    public private(set) var history: EDKDocumentHistory

    public init(
        document: EDKDesignDocument = EDKDesignDocument(),
        historyLimit: Int = 50,
        snapToGrid: Bool = false,
        gridStep: Double = 16
    ) {
        self.document = document
        self.selectedNodeID = document.nodes.first?.id
        self.snapToGrid = snapToGrid
        self.gridStep = gridStep
        self.history = EDKDocumentHistory(maxDepth: historyLimit)
    }

    public var canUndo: Bool { history.canUndo }
    public var canRedo: Bool { history.canRedo }

    public var orderedNodesByID: OrderedDictionary<EDKDesignNode.ID, EDKDesignNode> {
        document.orderedNodesByID
    }

    @discardableResult
    public func add(_ item: EDKPaletteItem, at point: CGPoint? = nil) -> EDKDesignNode.ID {
        history.record(document)
        let nodeID = document.addNode(item.makeNode(), at: point)
        selectedNodeID = nodeID
        return nodeID
    }

    @discardableResult
    public func add(_ block: EDKCraftedBlock, at point: CGPoint? = nil) -> [EDKDesignNode.ID] {
        history.record(document)
        let nodeIDs = document.addBlock(block, at: point)
        selectedNodeID = nodeIDs.last
        return nodeIDs
    }

    public func updateFrame(id: EDKDesignNode.ID, frame: EDKDesignFrame, recordHistory: Bool = false) {
        if recordHistory {
            history.record(document)
        }
        let adjusted = snapToGrid ? frame.snapped(to: gridStep) : frame
        document.updateFrame(id: id, frame: adjusted)
    }

    public func recordSnapshot() {
        history.record(document)
    }

    public func updateStyle(id: EDKDesignNode.ID, mutate: (inout EDKComponentStyle) -> Void) {
        history.record(document)
        document.updateStyle(id: id, mutate: mutate)
    }

    public func updateContent(id: EDKDesignNode.ID, mutate: (inout EDKComponentContent) -> Void) {
        history.record(document)
        document.updateContent(id: id, mutate: mutate)
    }

    @discardableResult
    public func duplicateSelectedNode() -> EDKDesignNode.ID? {
        guard let selectedNodeID else { return nil }
        history.record(document)
        let duplicatedID = document.duplicateNode(id: selectedNodeID)
        if let duplicatedID {
            self.selectedNodeID = duplicatedID
        }
        return duplicatedID
    }

    public func bringSelectedForward() {
        guard let selectedNodeID else { return }
        history.record(document)
        document.bringForward(id: selectedNodeID)
    }

    public func sendSelectedBackward() {
        guard let selectedNodeID else { return }
        history.record(document)
        document.sendBackward(id: selectedNodeID)
    }

    public func loadDocument(_ nextDocument: EDKDesignDocument) {
        history.record(document)
        document = nextDocument
        selectedNodeID = nextDocument.nodes.first?.id
    }

    public func undo() {
        guard let previous = history.undo(current: document) else { return }
        document = previous
        if let selectedNodeID, document.orderedNodesByID[selectedNodeID] == nil {
            self.selectedNodeID = document.nodes.last?.id
        }
    }

    public func redo() {
        guard let next = history.redo(current: document) else { return }
        document = next
        if let selectedNodeID, document.orderedNodesByID[selectedNodeID] == nil {
            self.selectedNodeID = document.nodes.last?.id
        }
    }

    public func select(_ id: EDKDesignNode.ID?) {
        selectedNodeID = id
    }

    public func removeSelectedNode() {
        guard let selectedNodeID else { return }
        history.record(document)
        document.removeNode(id: selectedNodeID)
        self.selectedNodeID = document.nodes.last?.id
    }

    public var selectedNode: EDKDesignNode? {
        guard let selectedNodeID else { return nil }
        return document.orderedNodesByID[selectedNodeID]
    }

    public static func sample() -> EDKDesignCanvasStore {
        let badge = EDKDesignNode(
            kind: .badge,
            frame: EDKDesignFrame(x: 32, y: 40, width: 112, height: 30),
            content: EDKComponentContent(title: "Liquid Glass", symbolName: "sparkles"),
            style: EDKComponentStyle(variant: .info, size: .small, cornerRadius: 999)
        )
        let card = EDKDesignNode(
            kind: .card,
            frame: EDKDesignFrame(x: 32, y: 84, width: 326, height: 156),
            content: EDKComponentContent(title: "SwiftBlocks Studio", subtitle: "Compose Liquid Glass surfaces, inspect tokens, and export Xcode projects."),
            style: EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: 18, glassTintEnabled: true)
        )
        let button = EDKDesignNode(
            kind: .button,
            frame: EDKDesignFrame(x: 32, y: 256, width: 168, height: 50),
            content: EDKComponentContent(title: "Get Started"),
            style: EDKComponentStyle(variant: .primary, size: .medium, cornerRadius: 12)
        )
        return EDKDesignCanvasStore(document: EDKDesignDocument(name: "WelcomeScreen", nodes: [badge, card, button]))
    }
}
