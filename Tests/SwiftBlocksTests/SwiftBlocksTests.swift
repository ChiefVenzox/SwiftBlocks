import Foundation
import OrderedCollections
import Testing
#if canImport(CoreGraphics)
import CoreGraphics
#endif
#if Configuration && canImport(Configuration)
import Configuration
#endif
#if XcodeExport && canImport(XcodeProjectFormat)
import XcodeProjectFormat
#endif
@testable import SwiftBlocks

@Test func documentAddsNodeAtDropPoint() throws {
    var document = EDKDesignDocument(canvasWidth: 320, canvasHeight: 640)
    let node = EDKPaletteItem(kind: .button, variant: .primary).makeNode()

    let nodeID = document.addNode(node, at: CGPoint(x: 160, y: 120))

    let addedNode = try #require(document.nodes.first { $0.id == nodeID })
    #expect(addedNode.frame.x == 88)
    #expect(addedNode.frame.y == 96)
}

@Test func documentClampsMovedFrameToCanvas() throws {
    var document = EDKDesignDocument(canvasWidth: 200, canvasHeight: 200)
    let nodeID = document.addNode(EDKDesignNode(kind: .card))

    document.updateFrame(
        id: nodeID,
        frame: EDKDesignFrame(x: 180, y: 190, width: 80, height: 80)
    )

    let node = try #require(document.nodes.first { $0.id == nodeID })
    #expect(node.frame.x == 120)
    #expect(node.frame.y == 120)
}

@Test func documentUpdatesNodeStyle() throws {
    var document = EDKDesignDocument()
    let nodeID = document.addNode(EDKDesignNode(kind: .button))

    document.updateStyle(id: nodeID) { style in
        style.variant = .success
        style.size = .large
    }

    let node = try #require(document.nodes.first { $0.id == nodeID })
    #expect(node.style.variant == .success)
    #expect(node.style.size == .large)
}

@Test func localAutoCraftCreatesTwoSuggestions() {
    let engine = EDKLocalAutoCraftEngine()
    let request = EDKCraftRequest(prompt: "login header", intent: .header, variant: .success, cornerRadius: 18)

    let blocks = engine.craft(request)

    #expect(blocks.count == 2)
    #expect(blocks.allSatisfy { !$0.nodes.isEmpty })
    #expect(blocks.flatMap(\.nodes).contains { $0.style.cornerRadius == 18 })
}

@Test func documentAddsCraftedBlockWithFreshIDs() throws {
    let engine = EDKLocalAutoCraftEngine()
    let block = try #require(engine.craft(EDKCraftRequest(intent: .button)).first)
    var document = EDKDesignDocument(canvasWidth: 390, canvasHeight: 844)

    let firstIDs = document.addBlock(block, at: CGPoint(x: 100, y: 100))
    let secondIDs = document.addBlock(block, at: CGPoint(x: 100, y: 180))

    #expect(firstIDs.count == block.nodes.count)
    #expect(secondIDs.count == block.nodes.count)
    #expect(Set(firstIDs).isDisjoint(with: Set(secondIDs)))
    #expect(document.nodes.count == block.nodes.count * 2)
}

@Test func workspaceTabsIncludeCraftInExpectedOrder() {
    #expect(SwiftBlocksWorkspaceTab.allCases.map(\.rawValue) == [
        "Blocks",
        "Canvas",
        "Inspector",
        "Tokens",
        "Templates",
        "Craft",
        "Export",
    ])
}

@Test(arguments: [
    SwiftBlocksCraftComponentType.button,
    .card,
    .formRow,
    .heroSection,
    .settingsCell,
    .badge,
    .alert,
    .toolbar,
    .pricingCard,
    .profileHeader,
])
func craftGeneratorCreatesDeterministicSwiftUICodeForComponents(componentType: SwiftBlocksCraftComponentType) {
    let request = SwiftBlocksCraftRequest(
        prompt: "glass login button",
        componentType: componentType,
        style: .glass
    )

    let result = SwiftBlocksCraftGenerator.generate(from: request)

    #expect(result.title == "glass login button")
    #expect(result.swiftUICode.contains(".background(.ultraThinMaterial"))
}

@Test func craftGeneratorFallsBackToGenericCustomBlock() {
    let request = SwiftBlocksCraftRequest(
        prompt: "",
        componentType: .emptyState,
        style: .outline
    )

    let result = SwiftBlocksCraftGenerator.generate(from: request)

    #expect(result.title == "Empty State")
    #expect(result.description.contains("generic local component"))
    #expect(result.swiftUICode.contains("Customize this generated SwiftUI block."))
}

@Suite("Swift Collections: Deque History & OrderedDictionary Tokens")
struct SwiftCollectionsIntegrationTests {
    @Test func dequeDocumentHistorySupportsBoundedUndoAndRedo() {
        var history = EDKDocumentHistory(maxDepth: 2)
        let d0 = EDKDesignDocument(name: "Step0")
        let d1 = EDKDesignDocument(name: "Step1")
        let d2 = EDKDesignDocument(name: "Step2")
        let d3 = EDKDesignDocument(name: "Step3")

        history.record(d0)
        history.record(d1)
        history.record(d2) // Evicts d0 because maxDepth == 2

        #expect(history.undoCount == 2)

        let undoneOnce = history.undo(current: d3)
        #expect(undoneOnce?.name == "Step2")
        #expect(history.canRedo)

        let undoneTwice = history.undo(current: d2)
        #expect(undoneTwice?.name == "Step1")
        #expect(!history.canUndo)

        let redone = history.redo(current: d1)
        #expect(redone?.name == "Step2")
    }

    @MainActor
    @Test func canvasStoreSupportsUndoRedoDuplicateAndLayerOrdering() throws {
        let store = EDKDesignCanvasStore(document: EDKDesignDocument(), snapToGrid: true, gridStep: 16)
        let firstID = store.add(EDKPaletteItem(kind: .badge, variant: .info), at: CGPoint(x: 100, y: 100))
        let secondID = try #require(store.duplicateSelectedNode())

        #expect(store.document.nodes.count == 2)
        #expect(Array(store.orderedNodesByID.keys) == [firstID, secondID])

        store.sendSelectedBackward()
        #expect(Array(store.orderedNodesByID.keys) == [secondID, firstID])

        store.updateFrame(id: secondID, frame: EDKDesignFrame(x: 23, y: 39, width: 110, height: 30), recordHistory: true)
        #expect(store.selectedNode?.frame.x == 16)
        #expect(store.selectedNode?.frame.y == 32)

        store.undo()
        store.undo()
        #expect(Array(store.orderedNodesByID.keys) == [firstID, secondID])

        store.redo()
        #expect(Array(store.orderedNodesByID.keys) == [secondID, firstID])
    }

    @Test(arguments: EDKThemePreset.allCases)
    func orderedColorTokensMaintainCanonicalSemanticOrderAndContrast(preset: EDKThemePreset) {
        let theme = EDKTheme.theme(for: preset)
        #expect(Array(theme.tokens.orderedEntries.keys) == [
            "primary", "secondary", "success", "danger", "warning", "info", "light", "dark", "canvas", "stroke",
        ])

        let parsed = EDKRGBA(hex: "#0D5CEF")
        #expect(parsed?.hexString == "#0D5CEF")
        #expect(EDKRGBA.white.contrastRatio(with: EDKRGBA(red: 0, green: 0, blue: 0)) > 20)
    }
}

@Suite("FoundationModelsUtilities Patterns: Skills, Activations & History")
struct FoundationModelsPatternsTests {
    @Test func skillActivationsToggleAndEnforceNonDeactivatableInstructions() {
        let activations = EDKSkillActivations()
        let skillSet = EDKCraftSkillSet(activations: activations, strictSchema: true) {
            EDKCraftSkill(
                name: "mandatory-hig",
                description: "Enforce 44pt targets",
                instructions: "Minimum 44pt height.",
                allowsDeactivation: false
            )
            EDKCraftSkill(
                name: "liquid-glass",
                description: "Prefer Liquid Glass",
                prompt: "Use .glassEffect."
            )
        }

        activations.activate("mandatory-hig", in: skillSet.skills)
        activations.activate("liquid-glass", in: skillSet.skills)
        #expect(activations.activeSkillNames == ["mandatory-hig", "liquid-glass"])
        #expect(skillSet.eligibleSkillNames == ["liquid-glass"])

        // Non-deactivatable skill stays active when toggle/deactivate is called.
        activations.deactivate("mandatory-hig", in: skillSet.skills)
        activations.toggle("liquid-glass", in: skillSet.skills)
        #expect(activations.activeSkillNames == ["mandatory-hig"])
        #expect(skillSet.resolvedInstructions(base: "Base").contains("[mandatory-hig]"))
    }

    @Test func transcriptPipelineAppliesOutsideInCompression() {
        let pipeline = EDKTranscriptPipeline()
            .summarizeHistory(entryThreshold: 3)
            .rollingWindow(entries: 4)
            .droppingCompletedToolCalls()

        let history: [EDKTranscriptEntry] = [
            .instructions("System rules"),
            .prompt("Create a login card"),
            .toolCall(id: "t1", name: "activate_skill", arguments: "{\"skill\":\"liquid-glass\"}"),
            .toolOutput(id: "t1", output: "Activated"),
            .response("LoginCard v1"),
            .prompt("Add a forgot password button"),
            .response("LoginCard v2"),
            .prompt("Export for iPhone"),
        ]

        let compressed = pipeline.apply(to: history)
        #expect(compressed.count == 2)
        if case .instructions(let sys) = compressed[0] {
            #expect(sys == "System rules")
        } else {
            Issue.record("Expected leading instructions entry to be preserved")
        }
        if case .prompt(let combined) = compressed[1] {
            #expect(combined.contains("Prior session summary:"))
            #expect(combined.contains("Export for iPhone"))
            #expect(!combined.contains("activate_skill"))
        } else {
            Issue.record("Expected summarized prompt entry")
        }
    }

    @Test func chatCompletionsEndpointResolvesStandardPaths() throws {
        let base = try #require(URL(string: "http://localhost:8000"))
        let v1 = try #require(URL(string: "http://localhost:8000/v1"))
        #expect(EDKChatCompletionsEndpoint(name: "local", url: base).completionsURL.absoluteString == "http://localhost:8000/v1/chat/completions")
        #expect(EDKChatCompletionsEndpoint(name: "local", url: v1).completionsURL.absoluteString == "http://localhost:8000/v1/chat/completions")
    }

    @Test func activeCraftSkillsEnrichGeneratedCodeAndBlocks() async {
        let activations = EDKSkillActivations(active: ["liquid-glass", "accessibility-first", "apple-hig"])
        let skillSet = EDKCraftSkillSet.builtIn(activations: activations)
        let coordinator = EDKAutoCraftCoordinator()

        let output = await coordinator.craft(
            EDKCraftRequest(prompt: "pricing card", intent: .card, variant: .primary, cornerRadius: 10),
            skillSet: skillSet
        )
        #expect(output.blocks.count == 2)
        #expect(output.blocks.flatMap(\.nodes).allSatisfy { $0.style.cornerRadius >= 18 })

        let codeResult = SwiftBlocksCraftGenerator.generate(
            from: SwiftBlocksCraftRequest(
                prompt: "Checkout CTA",
                componentType: .button,
                style: .liquidGlass,
                activeSkills: activations.activeSkillNames
            )
        )
        #expect(codeResult.swiftUICode.contains(".accessibilityLabel(\"Checkout CTA\")"))
        #expect(codeResult.swiftUICode.contains(".frame(minHeight: 44)"))
    }
}

#if XcodeExport && canImport(XcodeProjectFormat)
@Suite("Apple XcodeProjectFormat: project.xcproj Export & Validation")
struct XcodeProjectFormatExportTests {
    @Test func exporterBuildsValidRoundTrippableXcodeProjectWithTraits() throws {
        let exporter = EDKXcodeProjectExporter()
        let template = EDKTemplateCatalog.liquidGlassDashboard
        let options = EDKXcodeProjectExportOptions(
            appName: "GlassDemo",
            organizationName: "ChiefVenzox",
            enabledPackageTraits: ["XcodeExport", "Configuration", "Diagnostics"]
        )

        let bundle = try exporter.exportBundle(from: template.document, theme: .liquidGlass, options: options)
        #expect(bundle.appName == "GlassDemo")
        #expect(bundle.screenSwiftSource.contains("public struct DashboardScreenView: View"))
        #expect(bundle.designTokensJSON.contains("\"$schema\": \"https://tr.designtokens.org/format/\""))

        let data = Data(bundle.projectXCProjJSON.utf8)
        let decoded = try XCSchema.Project(jsonRepresentation: data)
        #expect(decoded.organizationName == "ChiefVenzox")
        #expect(decoded.targets.map(\.name) == ["GlassDemo"])
        #expect(decoded.packages.count == 1)
        #expect(decoded.packages.first?.traits == ["XcodeExport", "Configuration", "Diagnostics"])
    }
}
#endif

#if Configuration && canImport(Configuration)
@Suite("Apple Swift Configuration: Layered Workspace Reader")
struct SwiftConfigurationIntegrationTests {
    @Test func workspaceConfigurationReadsOverridesAndBuildsCustomTheme() {
        let presetKey = AbsoluteConfigKey(["swiftblocks", "theme", "preset"], context: [:])
        let hexKey = AbsoluteConfigKey(["swiftblocks", "theme", "primaryHex"], context: [:])
        let widthKey = AbsoluteConfigKey(["swiftblocks", "canvas", "width"], context: [:])

        let config = EDKWorkspaceConfiguration.resolved(
            overrides: [
                presetKey: "midnight",
                hexKey: "#FF3366",
                widthKey: 430.0,
            ],
            includeEnvironment: false
        )

        #expect(config.themePreset == .midnight)
        #expect(config.canvasWidth == 430)

        let theme = config.makeTheme()
        #expect(theme.preset == .midnight)
        #expect(theme.tokens.primary.hexString == "#FF3366")
    }
}
#endif

#if Diagnostics
@Suite("Apple Swift Log OSLog: Privacy Sensitivity Redaction")
struct PrivacyDiagnosticsTests {
    @Test func redactionLogHandlerRedactsPromptsWhileKeepingPublicTelemetry() throws {
        let buffer = EDKBufferedLogHandler()
        let diagnostics = EDKDiagnostics(
            category: "test",
            redactSensitiveValues: true,
            customHandler: { _ in buffer }
        )

        diagnostics.recordCraft(
            prompt: "secret internal banking screen",
            componentKind: "card",
            runtime: "local",
            activeSkills: ["liquid-glass"]
        )

        let entry = try #require(buffer.entries.first)
        #expect(entry.metadata["prompt"] == "<redacted>")
        #expect(entry.metadata["component"] == "card")
        #expect(entry.metadata["runtime"] == "local")
        #expect(entry.metadata["skills"] == "liquid-glass")
    }
}
#endif

@Suite("SwiftUI Code Generation, Templates &Backward-Compatible Codable")
struct ExportAndSerializationTests {
    @Test func swiftUICodeGeneratorSupportsBothDialectsAndLayouts() {
        let generator = EDKSwiftUICodeGenerator()
        let doc = EDKTemplateCatalog.onboarding.document

        let sdkFlow = generator.generate(
            from: doc,
            options: EDKSwiftUICodeGeneratorOptions(
                viewName: "OnboardingView",
                layoutMode: .verticalFlow,
                dialect: .swiftBlocks,
                themePreset: .liquidGlass
            )
        )
        #expect(sdkFlow.contains("import SwiftBlocks"))
        #expect(sdkFlow.contains("EDKBadge(\"SwiftBlocks 2\""))
        #expect(sdkFlow.contains("EDKInputField(\"Work Email\""))
        #expect(sdkFlow.contains(".edkTheme(.liquidGlass)"))

        let standaloneCanvas = generator.generate(
            from: doc,
            options: EDKSwiftUICodeGeneratorOptions(
                viewName: "StandaloneOnboarding",
                layoutMode: .canvasCoordinates,
                dialect: .standaloneSwiftUI
            )
        )
        #expect(!standaloneCanvas.contains("import SwiftBlocks"))
        #expect(standaloneCanvas.contains("ZStack(alignment: .topLeading)"))
        #expect(standaloneCanvas.contains(".offset(x: 28, y: 44)"))
    }

    @Test func legacyDocumentJSONDecodesCleanlyWithNewSchemaDefaults() throws {
        let legacyJSON = """
        {
          "canvasWidth": 390,
          "canvasHeight": 844,
          "nodes": [
            {
              "id": "E621E1F8-C36C-495A-93FC-0C247A3E6E5F",
              "kind": "button",
              "frame": { "x": 20, "y": 40, "width": 140, "height": 48 },
              "content": { "title": "Legacy CTA", "subtitle": "" },
              "style": { "variant": "primary", "size": "medium", "cornerRadius": 8 }
            }
          ]
        }
        """
        let decoded = try EDKDesignDocument(jsonData: Data(legacyJSON.utf8))
        #expect(decoded.name == "MainScreen")
        #expect(decoded.nodes.first?.style.horizontalAlignment == .leading)
        #expect(decoded.nodes.first?.style.opacity == 1.0)
        #expect(decoded.nodes.first?.style.glassTintEnabled == false)
    }
}
