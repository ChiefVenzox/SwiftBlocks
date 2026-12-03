import Foundation
import Observation
import OrderedCollections
import Synchronization

/// Just-in-time craft skill modeled after `apple/foundation-models-utilities` (`Skill` & `Skills`).
///
/// Supports both prompt-based skills (injected per turn as tool/prompt context without mutating
/// system prefix) and instructions-based skills (persistent system-level design rules with optional deactivation).
public struct EDKCraftSkill: Identifiable, Sendable {
    public enum Delivery: Equatable, Sendable {
        case prompt(String)
        case instructions(String, allowsDeactivation: Bool)
    }

    public let name: String
    public let description: String
    public let delivery: Delivery
    private let onActivateHandler: (@Sendable () -> Void)?
    private let onDeactivateHandler: (@Sendable () -> Void)?

    public var id: String { name }

    public var allowsDeactivation: Bool {
        switch delivery {
        case .prompt:
            true
        case .instructions(_, let allowsDeactivation):
            allowsDeactivation
        }
    }

    public var bodyText: String {
        switch delivery {
        case .prompt(let body), .instructions(let body, _):
            body
        }
    }

    public init(
        name: String,
        description: String,
        prompt: String,
        onActivate: (@Sendable () -> Void)? = nil
    ) {
        self.name = name
        self.description = description
        self.delivery = .prompt(prompt)
        self.onActivateHandler = onActivate
        self.onDeactivateHandler = nil
    }

    public init(
        name: String,
        description: String,
        instructions: String,
        allowsDeactivation: Bool = true,
        onActivate: (@Sendable () -> Void)? = nil,
        onDeactivate: (@Sendable () -> Void)? = nil
    ) {
        self.name = name
        self.description = description
        self.delivery = .instructions(instructions, allowsDeactivation: allowsDeactivation)
        self.onActivateHandler = onActivate
        self.onDeactivateHandler = onDeactivate
    }

    func notifyActivated() {
        onActivateHandler?()
    }

    func notifyDeactivated() {
        onDeactivateHandler?()
    }
}

/// Observable, thread-safe skill activation store modeled on `FoundationModelsUtilities.SkillActivations`,
/// combining `ObservationRegistrar` with Swift 6 `Synchronization.Mutex` and `OrderedSet` (`apple/swift-collections`).
public final class EDKSkillActivations: Observable, Sendable {
    private let registrar = ObservationRegistrar()
    private let storage: Mutex<OrderedSet<String>>

    public init(active: some Sequence<String> = []) {
        self.storage = Mutex(OrderedSet(active))
    }

    public var activeSkillNames: [String] {
        registrar.access(self, keyPath: \.activeSkillNames)
        return storage.withLock { Array($0) }
    }

    public func isActive(_ name: String) -> Bool {
        registrar.access(self, keyPath: \.activeSkillNames)
        return storage.withLock { $0.contains(name) }
    }

    public func activate(_ name: String, in catalog: [EDKCraftSkill] = []) {
        let inserted = registrar.withMutation(of: self, keyPath: \.activeSkillNames) {
            storage.withLock { $0.append(name).inserted }
        }
        if inserted, let skill = catalog.first(where: { $0.name == name }) {
            skill.notifyActivated()
        }
    }

    public func deactivate(_ name: String, in catalog: [EDKCraftSkill] = []) {
        if let skill = catalog.first(where: { $0.name == name }), !skill.allowsDeactivation {
            return
        }
        let removed = registrar.withMutation(of: self, keyPath: \.activeSkillNames) {
            storage.withLock { $0.remove(name) != nil }
        }
        if removed, let skill = catalog.first(where: { $0.name == name }) {
            skill.notifyDeactivated()
        }
    }

    public func toggle(_ name: String, in catalog: [EDKCraftSkill] = []) {
        if isActive(name) {
            deactivate(name, in: catalog)
        } else {
            activate(name, in: catalog)
        }
    }
}

@resultBuilder
public struct EDKSkillsBuilder {
    public static func buildBlock(_ components: [EDKCraftSkill]...) -> [EDKCraftSkill] {
        components.flatMap { $0 }
    }

    public static func buildExpression(_ expression: EDKCraftSkill) -> [EDKCraftSkill] {
        [expression]
    }

    public static func buildExpression(_ expression: EDKCraftSkill?) -> [EDKCraftSkill] {
        expression.map { [$0] } ?? []
    }

    public static func buildExpression(_ expression: [EDKCraftSkill]) -> [EDKCraftSkill] {
        expression
    }

    public static func buildOptional(_ component: [EDKCraftSkill]?) -> [EDKCraftSkill] {
        component ?? []
    }

    public static func buildEither(first component: [EDKCraftSkill]) -> [EDKCraftSkill] {
        component
    }

    public static func buildEither(second component: [EDKCraftSkill]) -> [EDKCraftSkill] {
        component
    }

    public static func buildArray(_ components: [[EDKCraftSkill]]) -> [EDKCraftSkill] {
        components.flatMap { $0 }
    }
}

public struct EDKCraftSkillSet: Sendable {
    public let activations: EDKSkillActivations
    public let skills: [EDKCraftSkill]
    public let strictSchema: Bool

    public init(
        activations: EDKSkillActivations = EDKSkillActivations(),
        strictSchema: Bool = false,
        @EDKSkillsBuilder content: () -> [EDKCraftSkill]
    ) {
        self.activations = activations
        self.strictSchema = strictSchema
        self.skills = content()
    }

    public init(
        activations: EDKSkillActivations = EDKSkillActivations(),
        strictSchema: Bool = false,
        skills: [EDKCraftSkill]
    ) {
        self.activations = activations
        self.strictSchema = strictSchema
        self.skills = skills
    }

    public var synthesizedToolName: String {
        skills.contains(where: \.allowsDeactivation) ? "toggle_skill" : "activate_skill"
    }

    public var eligibleSkillNames: [String] {
        guard strictSchema else { return skills.map(\.name) }
        return skills.compactMap { skill in
            if activations.isActive(skill.name) && !skill.allowsDeactivation {
                return nil
            }
            return skill.name
        }
    }

    public var activeSkills: [EDKCraftSkill] {
        let names = Set(activations.activeSkillNames)
        return skills.filter { names.contains($0.name) }
    }

    /// Composes system instructions by keeping unactivated skills lightweight (name + description only)
    /// and splicing only active instructions-based skills into the prompt prefix.
    public func resolvedInstructions(base: String) -> String {
        var sections = [base]
        let catalogIndex = skills.map { "- \($0.name): \($0.description)" }.joined(separator: "\n")
        if !catalogIndex.isEmpty {
            sections.append("Available Skills:\n\(catalogIndex)")
        }
        for skill in activeSkills {
            if case .instructions(let text, _) = skill.delivery {
                sections.append("[\(skill.name)]\n\(text)")
            }
        }
        return sections.joined(separator: "\n\n")
    }

    public func resolvedPromptAugmentations() -> [String] {
        activeSkills.compactMap { skill in
            if case .prompt(let body) = skill.delivery {
                return "[\(skill.name)] \(body)"
            }
            return nil
        }
    }

    public static func builtIn(activations: EDKSkillActivations = EDKSkillActivations()) -> EDKCraftSkillSet {
        EDKCraftSkillSet(activations: activations, strictSchema: true) {
            EDKCraftSkill(
                name: "liquid-glass",
                description: "Prefer iOS 26 / macOS 26 / visionOS 26 Liquid Glass surfaces and GlassEffectContainer",
                instructions: "Prefer .glass variant, translucent radii (>= 18pt), and .glassEffect(.regular.interactive()) with material fallbacks."
            )
            EDKCraftSkill(
                name: "accessibility-first",
                description: "Emit VoiceOver labels, hints, selection traits, and Dynamic Type friendly hierarchy",
                prompt: "Attach .accessibilityLabel, .accessibilityHint, and WCAG AA contrast tokens to interactive blocks."
            )
            EDKCraftSkill(
                name: "apple-hig",
                description: "Follow Apple Human Interface Guidelines touch targets (>= 44pt) and continuous corners",
                instructions: "Ensure interactive controls maintain at least 44pt height and continuous rounded corners."
            )
            EDKCraftSkill(
                name: "compact-mobile",
                description: "Optimize layout spacing and density for compact iPhone viewports",
                prompt: "Use compact vertical rhythm and single-column widths fitting inside 390pt."
            )
        }
    }
}

/// Multi-turn session transcript entry and outside-in history compression pipeline
/// modeled after `apple/foundation-models-utilities` (`droppingCompletedToolCalls`, `rollingWindow`, `summarizeHistory`).
public enum EDKTranscriptEntry: Equatable, Sendable {
    case instructions(String)
    case prompt(String)
    case toolCall(id: String, name: String, arguments: String)
    case toolOutput(id: String, output: String)
    case response(String)
}

public struct EDKTranscriptPipeline: Sendable {
    private let transforms: [@Sendable ([EDKTranscriptEntry]) -> [EDKTranscriptEntry]]

    public init() {
        self.transforms = []
    }

    private init(transforms: [@Sendable ([EDKTranscriptEntry]) -> [EDKTranscriptEntry]]) {
        self.transforms = transforms
    }

    /// Drops completed `.toolCall` / `.toolOutput` pairs prior to the latest assistant turn.
    public func droppingCompletedToolCalls() -> EDKTranscriptPipeline {
        let step: @Sendable ([EDKTranscriptEntry]) -> [EDKTranscriptEntry] = { entries in
            guard let cutoff = entries.lastIndex(where: {
                switch $0 {
                case .response, .toolCall: true
                default: false
                }
            }) else {
                return entries
            }
            let prefix = entries[..<cutoff].filter { entry in
                switch entry {
                case .toolCall, .toolOutput: false
                default: true
                }
            }
            return Array(prefix) + Array(entries[cutoff...])
        }
        return EDKTranscriptPipeline(transforms: [step] + transforms)
    }

    /// Retains the leading `.instructions` entry (if present) plus the trailing `entries` items.
    public func rollingWindow(entries maxCount: Int) -> EDKTranscriptPipeline {
        let cap = max(1, maxCount)
        let step: @Sendable ([EDKTranscriptEntry]) -> [EDKTranscriptEntry] = { history in
            guard history.count > cap else { return history }
            if case .instructions = history.first {
                let tail = history.dropFirst().suffix(max(1, cap - 1))
                return [history[0]] + Array(tail)
            }
            return Array(history.suffix(cap))
        }
        return EDKTranscriptPipeline(transforms: [step] + transforms)
    }

    /// Summarizes prior turns into a compact third-person context entry when `history.count > entryThreshold`
    /// and the trailing entry is a `.prompt`.
    public func summarizeHistory(
        entryThreshold: Int,
        summaryPostamble: String = "Continue seamlessly without mentioning the summary."
    ) -> EDKTranscriptPipeline {
        let threshold = max(2, entryThreshold)
        let step: @Sendable ([EDKTranscriptEntry]) -> [EDKTranscriptEntry] = { history in
            guard history.count > threshold, case .prompt(let latestPrompt) = history.last else {
                return history
            }
            var preservedInstructions: EDKTranscriptEntry?
            var bodySlice = history.dropLast()
            if let first = bodySlice.first, case .instructions = first {
                preservedInstructions = first
                bodySlice = bodySlice.dropFirst()
            }
            let facts = bodySlice.compactMap { entry -> String? in
                switch entry {
                case .prompt(let text): "User requested: \(text)"
                case .response(let text): "Crafted: \(text)"
                default: nil
                }
            }.joined(separator: "; ")

            let combined = [
                "Prior session summary: \(facts).",
                summaryPostamble,
                latestPrompt,
            ].filter { !$0.isEmpty }.joined(separator: "\n")

            if let preservedInstructions {
                return [preservedInstructions, .prompt(combined)]
            }
            return [.prompt(combined)]
        }
        return EDKTranscriptPipeline(transforms: [step] + transforms)
    }

    /// Applies modifiers in outside-in order (outermost call runs first), matching `FoundationModelsUtilities`.
    public func apply(to history: [EDKTranscriptEntry]) -> [EDKTranscriptEntry] {
        transforms.reduce(history) { current, transform in
            transform(current)
        }
    }
}
