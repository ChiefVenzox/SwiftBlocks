import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
#if canImport(SwiftUI)
import SwiftUI
import UniformTypeIdentifiers
#endif
#if canImport(FoundationModels)
import FoundationModels
#endif

public enum EDKCraftIntent: String, CaseIterable, Codable, Identifiable, Sendable {
    case button
    case header
    case card
    case form
    case toolbar
    case landing

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .button: "Button"
        case .header: "Header"
        case .card: "Card"
        case .form: "Form"
        case .toolbar: "Toolbar"
        case .landing: "Landing"
        }
    }
}

public struct EDKCraftRequest: Codable, Equatable, Sendable {
    public var prompt: String
    public var intent: EDKCraftIntent
    public var variant: EDKVariant
    public var cornerRadius: Double
    public var activeSkills: [String]

    public init(
        prompt: String = "",
        intent: EDKCraftIntent = .landing,
        variant: EDKVariant = .primary,
        cornerRadius: Double = 12,
        activeSkills: [String] = []
    ) {
        self.prompt = prompt
        self.intent = intent
        self.variant = variant
        self.cornerRadius = cornerRadius
        self.activeSkills = activeSkills
    }

    private enum CodingKeys: String, CodingKey {
        case prompt
        case intent
        case variant
        case cornerRadius
        case activeSkills
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            prompt: try container.decodeIfPresent(String.self, forKey: .prompt) ?? "",
            intent: try container.decodeIfPresent(EDKCraftIntent.self, forKey: .intent) ?? .landing,
            variant: try container.decodeIfPresent(EDKVariant.self, forKey: .variant) ?? .primary,
            cornerRadius: try container.decodeIfPresent(Double.self, forKey: .cornerRadius) ?? 12,
            activeSkills: try container.decodeIfPresent([String].self, forKey: .activeSkills) ?? []
        )
    }
}

public struct EDKCraftedBlock: Codable, Equatable, Identifiable, Sendable {
    public var id: UUID
    public var title: String
    public var summary: String
    public var width: Double
    public var height: Double
    public var nodes: [EDKDesignNode]

    public init(
        id: UUID = UUID(),
        title: String,
        summary: String,
        width: Double,
        height: Double,
        nodes: [EDKDesignNode]
    ) {
        self.id = id
        self.title = title
        self.summary = summary
        self.width = width
        self.height = height
        self.nodes = nodes
    }
}

#if canImport(SwiftUI)
extension EDKCraftedBlock: Transferable {
    public static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .json)
    }
}
#endif

public struct EDKLocalAutoCraftEngine: Sendable {
    public init() {}

    public func craft(_ request: EDKCraftRequest) -> [EDKCraftedBlock] {
        let effective = applyingSkills(to: request)
        return switch effective.intent {
        case .button:
            craftButtons(effective)
        case .header:
            craftHeaders(effective)
        case .card:
            craftCards(effective)
        case .form:
            craftForms(effective)
        case .toolbar:
            craftToolbars(effective)
        case .landing:
            craftLanding(effective)
        }
    }

    private func applyingSkills(to request: EDKCraftRequest) -> EDKCraftRequest {
        var adjusted = request
        let skills = Set(request.activeSkills)
        if skills.contains("liquid-glass") {
            adjusted.cornerRadius = max(adjusted.cornerRadius, 18)
        }
        return adjusted
    }

    private func prefersGlass(_ request: EDKCraftRequest) -> Bool {
        request.variant == .glass || request.activeSkills.contains("liquid-glass")
    }

    private func minInteractiveHeight(_ base: Double, for request: EDKCraftRequest) -> Double {
        request.activeSkills.contains("apple-hig") ? max(44, base) : base
    }

    private func craftButtons(_ request: EDKCraftRequest) -> [EDKCraftedBlock] {
        let primaryHeight = minInteractiveHeight(56, for: request)
        let pairHeight = minInteractiveHeight(48, for: request)
        let glassTint = prefersGlass(request)
        return [
            EDKCraftedBlock(
                title: "Primary CTA",
                summary: "Single action button",
                width: 176,
                height: primaryHeight,
                nodes: [
                    node(
                        .button,
                        x: 0,
                        y: 0,
                        width: 176,
                        height: primaryHeight,
                        title: buttonTitle(from: request.prompt, fallback: "Continue"),
                        style: EDKComponentStyle(
                            variant: request.variant,
                            size: .large,
                            cornerRadius: request.cornerRadius,
                            glassTintEnabled: glassTint
                        )
                    ),
                ]
            ),
            EDKCraftedBlock(
                title: "Button Pair",
                summary: "Primary and secondary actions",
                width: 292,
                height: pairHeight,
                nodes: [
                    node(
                        .button,
                        x: 0,
                        y: 0,
                        width: 136,
                        height: pairHeight,
                        title: buttonTitle(from: request.prompt, fallback: "Save"),
                        style: EDKComponentStyle(
                            variant: request.variant,
                            size: .medium,
                            cornerRadius: request.cornerRadius,
                            glassTintEnabled: glassTint
                        )
                    ),
                    node(
                        .button,
                        x: 152,
                        y: 0,
                        width: 140,
                        height: pairHeight,
                        title: "Cancel",
                        style: EDKComponentStyle(
                            variant: prefersGlass(request) ? .glass : .light,
                            size: .medium,
                            cornerRadius: request.cornerRadius
                        )
                    ),
                ]
            ),
        ]
    }

    private func craftHeaders(_ request: EDKCraftRequest) -> [EDKCraftedBlock] {
        let ctaHeight = minInteractiveHeight(48, for: request)
        let compactButtonHeight = minInteractiveHeight(42, for: request)
        return [
            EDKCraftedBlock(
                title: "Hero Header",
                summary: "Title, supporting copy, CTA",
                width: 320,
                height: 180,
                nodes: [
                    node(.text, x: 0, y: 0, width: 288, height: 44, title: headline(from: request.prompt, fallback: "Build faster")),
                    node(.card, x: 0, y: 54, width: 320, height: 66, title: "Local crafted layout", subtitle: "Generated locally as editable SwiftBlocks.", style: EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: request.cornerRadius, glassTintEnabled: prefersGlass(request))),
                    node(.button, x: 0, y: 132, width: 154, height: ctaHeight, title: "Get Started", style: EDKComponentStyle(variant: request.variant, size: .medium, cornerRadius: request.cornerRadius)),
                ]
            ),
            EDKCraftedBlock(
                title: "Compact Header",
                summary: "Small title and action",
                width: 320,
                height: 94,
                nodes: [
                    node(.text, x: 0, y: 0, width: 188, height: 42, title: headline(from: request.prompt, fallback: "Dashboard")),
                    node(.button, x: 198, y: 0, width: 122, height: compactButtonHeight, title: "Create", style: EDKComponentStyle(variant: request.variant, size: .small, cornerRadius: request.cornerRadius)),
                    node(.card, x: 0, y: 52, width: 320, height: 40, title: "Ready", subtitle: "Drop into your canvas.", style: EDKComponentStyle(variant: prefersGlass(request) ? .glass : .light, size: .small, cornerRadius: request.cornerRadius)),
                ]
            ),
        ]
    }

    private func craftCards(_ request: EDKCraftRequest) -> [EDKCraftedBlock] {
        let buttonHeight = minInteractiveHeight(44, for: request)
        return [
            EDKCraftedBlock(
                title: "Feature Card",
                summary: "Glass surface with CTA",
                width: 288,
                height: 174,
                nodes: [
                    node(.card, x: 0, y: 0, width: 288, height: 118, title: headline(from: request.prompt, fallback: "Smart blocks"), subtitle: "Tune radius, color, and layout before dropping.", style: EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: request.cornerRadius, glassTintEnabled: prefersGlass(request))),
                    node(.button, x: 16, y: 130, width: 144, height: buttonHeight, title: "Apply", style: EDKComponentStyle(variant: request.variant, size: .small, cornerRadius: request.cornerRadius)),
                ]
            ),
            EDKCraftedBlock(
                title: "Status Card",
                summary: "Semantic card with badge and action",
                width: 288,
                height: 156,
                nodes: [
                    node(.badge, x: 0, y: 0, width: 96, height: 28, title: "Ready", symbolName: "sparkles", style: EDKComponentStyle(variant: .info, size: .small, cornerRadius: 999)),
                    node(.card, x: 0, y: 36, width: 288, height: 120, title: "Auto Craft", subtitle: "Two local suggestions are ready to place.", style: EDKComponentStyle(variant: prefersGlass(request) ? .glass : .light, size: .medium, cornerRadius: request.cornerRadius)),
                    node(.button, x: 142, y: 102, width: 126, height: minInteractiveHeight(40, for: request), title: "Review", style: EDKComponentStyle(variant: request.variant, size: .small, cornerRadius: request.cornerRadius)),
                ]
            ),
        ]
    }

    private func craftForms(_ request: EDKCraftRequest) -> [EDKCraftedBlock] {
        let actionHeight = minInteractiveHeight(46, for: request)
        let surfaceVariant: EDKVariant = prefersGlass(request) ? .glass : .light
        return [
            EDKCraftedBlock(
                title: "Sign-In Stack",
                summary: "Inputs with primary submit button",
                width: 312,
                height: 192,
                nodes: [
                    node(.input, x: 0, y: 0, width: 312, height: 54, title: "Email", symbolName: "envelope", placeholder: "you@domain.com", style: EDKComponentStyle(variant: surfaceVariant, size: .medium, cornerRadius: request.cornerRadius)),
                    node(.input, x: 0, y: 66, width: 312, height: 54, title: "Password", symbolName: "lock", placeholder: "••••••••", style: EDKComponentStyle(variant: surfaceVariant, size: .medium, cornerRadius: request.cornerRadius)),
                    node(.button, x: 0, y: 134, width: 312, height: actionHeight, title: buttonTitle(from: request.prompt, fallback: "Continue"), style: EDKComponentStyle(variant: request.variant, size: .medium, cornerRadius: request.cornerRadius)),
                ]
            ),
            EDKCraftedBlock(
                title: "Preference Row",
                summary: "Toggle and inline alert notice",
                width: 312,
                height: 142,
                nodes: [
                    node(.toggle, x: 0, y: 0, width: 312, height: 52, title: headline(from: request.prompt, fallback: "Smart Sync"), symbolName: "bolt.horizontal.fill", style: EDKComponentStyle(variant: surfaceVariant, size: .medium, cornerRadius: request.cornerRadius)),
                    node(.alert, x: 0, y: 64, width: 312, height: 78, title: "On-Device Privacy", subtitle: "Changes stay synced across previews.", symbolName: "checkmark.shield.fill", style: EDKComponentStyle(variant: .info, size: .small, cornerRadius: request.cornerRadius)),
                ]
            ),
        ]
    }

    private func craftToolbars(_ request: EDKCraftRequest) -> [EDKCraftedBlock] {
        [
            EDKCraftedBlock(
                title: "Liquid Glass Toolbar",
                summary: "Floating capsule action bar",
                width: 312,
                height: 54,
                nodes: [
                    EDKDesignNode(
                        kind: .toolbar,
                        frame: EDKDesignFrame(x: 0, y: 0, width: 312, height: 54),
                        content: EDKComponentContent(
                            title: headline(from: request.prompt, fallback: "Actions"),
                            symbolName: "wand.and.stars",
                            segments: ["Craft", "Inspect", "Export"]
                        ),
                        style: EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: 999, glassTintEnabled: true)
                    ),
                ]
            ),
            EDKCraftedBlock(
                title: "Segmented Filter Bar",
                summary: "Segmented mode switcher with badge",
                width: 312,
                height: 86,
                nodes: [
                    node(.badge, x: 0, y: 0, width: 108, height: 28, title: headline(from: request.prompt, fallback: "Workspace"), symbolName: "sparkles", style: EDKComponentStyle(variant: request.variant, size: .small, cornerRadius: 999)),
                    EDKDesignNode(
                        kind: .segmentedControl,
                        frame: EDKDesignFrame(x: 0, y: 38, width: 312, height: 44),
                        content: EDKComponentContent(title: "Mode", segments: ["Design", "Tokens", "Code"]),
                        style: EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: request.cornerRadius, glassTintEnabled: prefersGlass(request))
                    ),
                ]
            ),
        ]
    }

    private func craftLanding(_ request: EDKCraftRequest) -> [EDKCraftedBlock] {
        let buttonHeight = minInteractiveHeight(48, for: request)
        return [
            EDKCraftedBlock(
                title: "Onboarding Stack",
                summary: "Header, copy, and CTA",
                width: 318,
                height: 238,
                nodes: [
                    node(.text, x: 0, y: 0, width: 286, height: 48, title: headline(from: request.prompt, fallback: "Design with blocks")),
                    node(.card, x: 0, y: 62, width: 318, height: 112, title: "Local Auto Craft", subtitle: "Create editable blocks without leaving Xcode previews.", style: EDKComponentStyle(variant: .glass, size: .medium, cornerRadius: request.cornerRadius, glassTintEnabled: prefersGlass(request))),
                    node(.button, x: 0, y: 190, width: 156, height: buttonHeight, title: "Craft", style: EDKComponentStyle(variant: request.variant, size: .medium, cornerRadius: request.cornerRadius)),
                    node(.button, x: 168, y: 190, width: 150, height: buttonHeight, title: "Preview", style: EDKComponentStyle(variant: prefersGlass(request) ? .glass : .light, size: .medium, cornerRadius: request.cornerRadius)),
                ]
            ),
            EDKCraftedBlock(
                title: "Feature Panel",
                summary: "Card-led layout block",
                width: 318,
                height: 218,
                nodes: [
                    node(.card, x: 0, y: 0, width: 318, height: 154, title: headline(from: request.prompt, fallback: "SwiftBlocks"), subtitle: "A composed block with semantic color and radius controls.", style: EDKComponentStyle(variant: prefersGlass(request) ? .glass : .light, size: .medium, cornerRadius: request.cornerRadius)),
                    node(.button, x: 20, y: 170, width: 138, height: buttonHeight, title: "Insert", style: EDKComponentStyle(variant: request.variant, size: .medium, cornerRadius: request.cornerRadius)),
                ]
            ),
        ]
    }

    private func node(
        _ kind: EDKComponentKind,
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        title: String,
        subtitle: String = "",
        symbolName: String = "",
        placeholder: String = "",
        style: EDKComponentStyle = EDKComponentStyle()
    ) -> EDKDesignNode {
        EDKDesignNode(
            kind: kind,
            frame: EDKDesignFrame(x: x, y: y, width: width, height: height),
            content: EDKComponentContent(
                title: title,
                subtitle: subtitle,
                symbolName: symbolName,
                placeholder: placeholder
            ),
            style: style
        )
    }

    private func headline(from prompt: String, fallback: String) -> String {
        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return fallback }
        let words = trimmed.split(separator: " ").prefix(4).joined(separator: " ")
        return String(words.prefix(1)).uppercased() + String(words.dropFirst())
    }

    private func buttonTitle(from prompt: String, fallback: String) -> String {
        let lowercasedPrompt = prompt.lowercased()
        if lowercasedPrompt.contains("login") { return "Login" }
        if lowercasedPrompt.contains("save") { return "Save" }
        if lowercasedPrompt.contains("buy") { return "Buy Now" }
        if lowercasedPrompt.contains("start") { return "Start" }
        return fallback
    }
}

/// Execution backend used for Auto Craft generation.
public enum EDKAutoCraftRuntime: Equatable, Sendable {
    case localTemplates(reason: String?)
    case foundationModels
    case chatCompletions(model: String)

    public var title: String {
        switch self {
        case .localTemplates: "Local Templates"
        case .foundationModels: "Foundation Models"
        case .chatCompletions(let model): "Chat Completions (\(model))"
        }
    }
}

public struct EDKAutoCraftOutput: Equatable, Sendable {
    public var blocks: [EDKCraftedBlock]
    public var runtime: EDKAutoCraftRuntime

    public init(blocks: [EDKCraftedBlock], runtime: EDKAutoCraftRuntime) {
        self.blocks = blocks
        self.runtime = runtime
    }
}

/// OpenAI-compatible `/chat/completions` client configuration modeled after
/// `apple/foundation-models-utilities`'s `ChatCompletionsLanguageModel`.
public struct EDKChatCompletionsEndpoint: Equatable, Sendable {
    public var name: String
    public var url: URL
    public var additionalHeaders: [String: String]
    public var supportsGuidedGeneration: Bool

    public init(
        name: String,
        url: URL,
        additionalHeaders: [String: String] = [:],
        supportsGuidedGeneration: Bool = true
    ) {
        self.name = name
        self.url = url
        self.additionalHeaders = additionalHeaders
        self.supportsGuidedGeneration = supportsGuidedGeneration
    }

    /// Resolves `/chat/completions` or `/v1/chat/completions` matching `FoundationModelsUtilities`.
    public var completionsURL: URL {
        let path = url.path
        if path.hasSuffix("/chat/completions") {
            return url
        }
        if path.hasSuffix("/v1") || path.contains("/v1/") {
            return url.appendingPathComponent("chat/completions")
        }
        return url.appendingPathComponent("v1/chat/completions")
    }
}

/// Coordinates on-device `FoundationModels`, optional `ChatCompletions` endpoints,
/// `EDKCraftSkillSet` instructions, and deterministic `EDKLocalAutoCraftEngine` fallback.
public struct EDKAutoCraftCoordinator: Sendable {
    private let localEngine: EDKLocalAutoCraftEngine
    private let diagnostics: EDKDiagnostics

    public init(
        localEngine: EDKLocalAutoCraftEngine = EDKLocalAutoCraftEngine(),
        diagnostics: EDKDiagnostics = EDKDiagnostics(category: "craft")
    ) {
        self.localEngine = localEngine
        self.diagnostics = diagnostics
    }

    public func craft(
        _ request: EDKCraftRequest,
        skillSet: EDKCraftSkillSet? = nil,
        endpoint: EDKChatCompletionsEndpoint? = nil
    ) async -> EDKAutoCraftOutput {
        var enriched = request
        if let skillSet {
            let active = skillSet.activations.activeSkillNames
            if !active.isEmpty {
                enriched.activeSkills = Array(Set(enriched.activeSkills).union(active)).sorted()
            }
        }

        if let endpoint {
            do {
                let blocks = try await craftViaChatCompletions(enriched, skillSet: skillSet, endpoint: endpoint)
                if !blocks.isEmpty {
                    diagnostics.recordCraft(
                        prompt: enriched.prompt,
                        componentKind: enriched.intent.rawValue,
                        runtime: "chat-completions",
                        activeSkills: enriched.activeSkills
                    )
                    return EDKAutoCraftOutput(blocks: blocks, runtime: .chatCompletions(model: endpoint.name))
                }
            } catch {
                let fallback = localEngine.craft(enriched)
                return EDKAutoCraftOutput(
                    blocks: fallback,
                    runtime: .localTemplates(reason: "Chat completions unavailable (\(error.localizedDescription)); used local presets.")
                )
            }
        }

        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            let model = SystemLanguageModel.default
            if case .available = model.availability {
                do {
                    let instructions = (skillSet ?? EDKCraftSkillSet.builtIn()).resolvedInstructions(
                        base: "Create two compact SwiftBlocks layout suggestions inside a 390x844 canvas."
                    )
                    let session = LanguageModelSession(model: model, instructions: instructions)
                    let response = try await session.respond(to: enriched.prompt.isEmpty ? enriched.intent.title : enriched.prompt)
                    var generatedRequest = enriched
                    if enriched.prompt.isEmpty {
                        generatedRequest.prompt = String(response.content.prefix(36))
                    }
                    let blocks = localEngine.craft(generatedRequest)
                    diagnostics.recordCraft(
                        prompt: enriched.prompt,
                        componentKind: enriched.intent.rawValue,
                        runtime: "foundation-models",
                        activeSkills: enriched.activeSkills
                    )
                    return EDKAutoCraftOutput(blocks: blocks, runtime: .foundationModels)
                } catch {
                    return EDKAutoCraftOutput(
                        blocks: localEngine.craft(enriched),
                        runtime: .localTemplates(reason: error.localizedDescription)
                    )
                }
            }
        }
        #endif

        let blocks = localEngine.craft(enriched)
        diagnostics.recordCraft(
            prompt: enriched.prompt,
            componentKind: enriched.intent.rawValue,
            runtime: "local",
            activeSkills: enriched.activeSkills
        )
        return EDKAutoCraftOutput(blocks: blocks, runtime: .localTemplates(reason: nil))
    }

    private func craftViaChatCompletions(
        _ request: EDKCraftRequest,
        skillSet: EDKCraftSkillSet?,
        endpoint: EDKChatCompletionsEndpoint
    ) async throws -> [EDKCraftedBlock] {
        let systemPrompt = (skillSet ?? EDKCraftSkillSet.builtIn()).resolvedInstructions(
            base: "Return JSON matching {\"blocks\": [EDKCraftedBlock]} for SwiftBlocks."
        )
        let augmentations = skillSet?.resolvedPromptAugmentations() ?? []
        let userContent = ([request.prompt.isEmpty ? request.intent.title : request.prompt] + augmentations)
            .joined(separator: "\n")

        var payload: [String: Any] = [
            "model": endpoint.name,
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": userContent],
            ],
            "temperature": 0.4,
        ]
        if endpoint.supportsGuidedGeneration {
            payload["response_format"] = ["type": "json_object"]
        }

        var urlRequest = URLRequest(url: endpoint.completionsURL)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        for (header, value) in endpoint.additionalHeaders {
            urlRequest.setValue(value, forHTTPHeaderField: header)
        }
        urlRequest.httpBody = try JSONSerialization.data(withJSONObject: payload)

        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        struct ChatEnvelope: Decodable {
            struct Choice: Decodable {
                struct Message: Decodable { let content: String }
                let message: Message
            }
            let choices: [Choice]
        }
        struct PlanPayload: Decodable {
            let blocks: [EDKCraftedBlock]
        }

        let envelope = try JSONDecoder().decode(ChatEnvelope.self, from: data)
        guard let content = envelope.choices.first?.message.content.data(using: .utf8) else {
            return []
        }
        return try JSONDecoder().decode(PlanPayload.self, from: content).blocks
    }
}
