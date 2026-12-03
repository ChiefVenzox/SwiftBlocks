import Foundation
#if canImport(SwiftUI)
import SwiftUI
import UniformTypeIdentifiers
#endif

public struct EDKPaletteItem: Codable, Hashable, Identifiable, Sendable {
    public var kind: EDKComponentKind
    public var variant: EDKVariant

    public init(kind: EDKComponentKind, variant: EDKVariant = .primary) {
        self.kind = kind
        self.variant = variant
    }

    public var id: String {
        "\(kind.rawValue)-\(variant.rawValue)"
    }

    public static let basic: [EDKPaletteItem] = [
        EDKPaletteItem(kind: .button, variant: .primary),
        EDKPaletteItem(kind: .button, variant: .success),
        EDKPaletteItem(kind: .text, variant: .dark),
        EDKPaletteItem(kind: .card, variant: .glass),
        EDKPaletteItem(kind: .badge, variant: .info),
        EDKPaletteItem(kind: .input, variant: .light),
        EDKPaletteItem(kind: .alert, variant: .warning),
        EDKPaletteItem(kind: .segmentedControl, variant: .glass),
        EDKPaletteItem(kind: .toolbar, variant: .glass),
        EDKPaletteItem(kind: .toggle, variant: .light),
        EDKPaletteItem(kind: .divider, variant: .secondary),
        EDKPaletteItem(kind: .hStack, variant: .light),
        EDKPaletteItem(kind: .vStack, variant: .light),
        EDKPaletteItem(kind: .spacer, variant: .secondary),
    ]

    public func makeNode() -> EDKDesignNode {
        let radius: Double = switch kind {
        case .badge, .toolbar: 999
        case .button, .segmentedControl: 10
        case .card, .alert: 16
        default: 12
        }
        return EDKDesignNode(
            kind: kind,
            style: EDKComponentStyle(
                variant: variant,
                size: .medium,
                cornerRadius: radius,
                glassTintEnabled: variant == .glass && kind == .toolbar
            )
        )
    }
}

#if canImport(SwiftUI)
extension EDKPaletteItem: Transferable {
    public static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .json)
    }
}
#endif
