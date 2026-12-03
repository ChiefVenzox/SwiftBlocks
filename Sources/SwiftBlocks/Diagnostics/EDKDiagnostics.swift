import Foundation
import Synchronization
#if Diagnostics && canImport(Logging) && canImport(SensitivityAttribute)
public import Logging
import SensitivityAttribute
#endif
#if Diagnostics && canImport(OSLogHandler) && canImport(os)
import OSLogHandler
#endif

/// Privacy-aware structured telemetry for SwiftBlocks powered by
/// `apple/swift-log` and `apple/swift-log-oslog` (`SensitivityAttribute` + `OSLogHandler`).
///
/// User-authored prompts and freeform text are tagged `.sensitive` so `RedactionLogHandler`
/// and Darwin `OSLogHandler` automatically redact them (`"<redacted>"` / `<private>`),
/// while component kinds, variants, and counts are tagged `.public`.
public struct EDKDiagnostics: Sendable {
    public let category: String
    public let redactSensitiveValues: Bool

    #if Diagnostics && canImport(Logging) && canImport(SensitivityAttribute)
    public let logger: Logger

    public init(category: String = "workspace", redactSensitiveValues: Bool = true) {
        self.category = category
        self.redactSensitiveValues = redactSensitiveValues
        self.logger = Logger(label: "com.swiftblocks.\(category)") { label in
            #if canImport(OSLogHandler) && canImport(os)
            return OSLogHandler(subsystem: "com.swiftblocks.sdk", category: category)
            #else
            let stream = StreamLogHandler.standardOutput(label: label)
            return redactSensitiveValues ? RedactionLogHandler(wrapping: stream) : stream
            #endif
        }
    }

    public init<Handler: LogHandler>(
        category: String = "workspace",
        redactSensitiveValues: Bool = true,
        customHandler: @escaping @Sendable (String) -> Handler
    ) {
        self.category = category
        self.redactSensitiveValues = redactSensitiveValues
        self.logger = Logger(label: "com.swiftblocks.\(category)") { label in
            let handler = customHandler(label)
            return redactSensitiveValues ? RedactionLogHandler(wrapping: handler) : handler
        }
    }
    #else
    public init(category: String = "workspace", redactSensitiveValues: Bool = true) {
        self.category = category
        self.redactSensitiveValues = redactSensitiveValues
    }
    #endif

    public func recordCraft(prompt: String, componentKind: String, runtime: String, activeSkills: [String]) {
        #if Diagnostics && canImport(Logging) && canImport(SensitivityAttribute)
        let skillsSummary = activeSkills.isEmpty ? "none" : activeSkills.joined(separator: ",")
        logger.info(
            "Crafted SwiftBlocks component",
            metadata: [
                "prompt": "\(prompt, sensitivity: .sensitive)",
                "component": "\(componentKind, sensitivity: .public)",
                "runtime": "\(runtime, sensitivity: .public)",
                "skills": "\(skillsSummary, sensitivity: .public)",
            ]
        )
        #endif
    }

    public func recordExport(format: String, nodeCount: Int, projectName: String) {
        #if Diagnostics && canImport(Logging) && canImport(SensitivityAttribute)
        logger.info(
            "Exported SwiftBlocks artifact",
            metadata: [
                "format": "\(format, sensitivity: .public)",
                "nodes": "\(nodeCount, sensitivity: .public)",
                "project": "\(projectName, sensitivity: .sensitive)",
            ]
        )
        #endif
    }
}

#if Diagnostics && canImport(Logging)
/// Thread-safe in-memory `LogHandler` using Swift 6 `Synchronization.Mutex` and modern `LogEvent`,
/// useful for inspecting redacted diagnostic records in previews and tests.
public final class EDKBufferedLogHandler: LogHandler, Sendable {
    public struct Entry: Equatable, Sendable {
        public let level: Logger.Level
        public let message: String
        public let metadata: [String: String]
    }

    private struct State: Sendable {
        var logLevel: Logger.Level = .info
        var metadata: Logger.Metadata = [:]
        var entries: [Entry] = []
    }

    private let state = Mutex(State())

    public init() {}

    public var logLevel: Logger.Level {
        get { state.withLock { $0.logLevel } }
        set { state.withLock { $0.logLevel = newValue } }
    }

    public var metadata: Logger.Metadata {
        get { state.withLock { $0.metadata } }
        set { state.withLock { $0.metadata = newValue } }
    }

    public subscript(metadataKey key: String) -> Logger.Metadata.Value? {
        get { state.withLock { $0.metadata[key] } }
        set { state.withLock { $0.metadata[key] = newValue } }
    }

    public var entries: [Entry] {
        state.withLock { $0.entries }
    }

    public func log(event: LogEvent) {
        state.withLock { current in
            var merged = current.metadata
            if let metadata = event.metadata {
                merged.merge(metadata) { _, new in new }
            }
            let rendered = merged.mapValues { "\($0)" }
            current.entries.append(
                Entry(level: event.level, message: event.message.description, metadata: rendered)
            )
        }
    }
}
#endif
