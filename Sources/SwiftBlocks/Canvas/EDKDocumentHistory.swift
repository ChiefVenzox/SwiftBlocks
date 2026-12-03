import DequeModule
import Foundation

/// Bounded O(1) undo/redo history buffer powered by `Deque` from `apple/swift-collections`.
public struct EDKDocumentHistory: Equatable, Sendable {
    public private(set) var maxDepth: Int
    private var undoStack: Deque<EDKDesignDocument> = []
    private var redoStack: Deque<EDKDesignDocument> = []

    public init(maxDepth: Int = 50) {
        self.maxDepth = max(1, maxDepth)
    }

    public var canUndo: Bool { !undoStack.isEmpty }
    public var canRedo: Bool { !redoStack.isEmpty }
    public var undoCount: Int { undoStack.count }
    public var redoCount: Int { redoStack.count }

    /// Records the snapshot prior to a mutation, evicting the oldest snapshot in O(1) when full.
    public mutating func record(_ snapshot: EDKDesignDocument) {
        if undoStack.last == snapshot {
            return
        }
        if undoStack.count >= maxDepth {
            _ = undoStack.popFirst()
        }
        undoStack.append(snapshot)
        redoStack.removeAll(keepingCapacity: true)
    }

    public mutating func undo(current: EDKDesignDocument) -> EDKDesignDocument? {
        guard let previous = undoStack.popLast() else { return nil }
        if redoStack.count >= maxDepth {
            _ = redoStack.popFirst()
        }
        redoStack.append(current)
        return previous
    }

    public mutating func redo(current: EDKDesignDocument) -> EDKDesignDocument? {
        guard let next = redoStack.popLast() else { return nil }
        if undoStack.count >= maxDepth {
            _ = undoStack.popFirst()
        }
        undoStack.append(current)
        return next
    }

    public mutating func clear() {
        undoStack.removeAll()
        redoStack.removeAll()
    }
}
