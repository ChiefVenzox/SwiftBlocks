import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif

/// Pure-Swift RGBA color value used for deterministic token serialization,
/// contrast verification, and cross-platform theme evaluation.
public struct EDKRGBA: Codable, Equatable, Hashable, Sendable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var alpha: Double

    public init(red: Double, green: Double, blue: Double, alpha: Double = 1.0) {
        self.red = min(max(0, red), 1)
        self.green = min(max(0, green), 1)
        self.blue = min(max(0, blue), 1)
        self.alpha = min(max(0, alpha), 1)
    }

    public init?(hex: String) {
        let trimmed = hex.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        guard !trimmed.isEmpty else { return nil }

        let normalized: String
        if trimmed.count == 3 {
            normalized = trimmed.map { "\($0)\($0)" }.joined() + "FF"
        } else if trimmed.count == 6 {
            normalized = trimmed + "FF"
        } else if trimmed.count == 8 {
            normalized = trimmed
        } else {
            return nil
        }

        guard let value = UInt64(normalized, radix: 16) else { return nil }
        let r = Double((value >> 24) & 0xFF) / 255.0
        let g = Double((value >> 16) & 0xFF) / 255.0
        let b = Double((value >> 8) & 0xFF) / 255.0
        let a = Double(value & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: a)
    }

    public var hexString: String {
        let r = Int((red * 255.0).rounded())
        let g = Int((green * 255.0).rounded())
        let b = Int((blue * 255.0).rounded())
        if alpha >= 0.999 {
            return String(format: "#%02X%02X%02X", r, g, b)
        }
        let a = Int((alpha * 255.0).rounded())
        return String(format: "#%02X%02X%02X%02X", r, g, b, a)
    }

    /// WCAG 2.1 relative luminance.
    public var relativeLuminance: Double {
        func linearize(_ channel: Double) -> Double {
            channel <= 0.03928 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linearize(red) + 0.7152 * linearize(green) + 0.0722 * linearize(blue)
    }

    /// WCAG 2.1 contrast ratio (`1.0 ... 21.0`).
    public func contrastRatio(with other: EDKRGBA) -> Double {
        let l1 = max(relativeLuminance, other.relativeLuminance)
        let l2 = min(relativeLuminance, other.relativeLuminance)
        return (l1 + 0.05) / (l2 + 0.05)
    }

    public func meetsWCAGAA(on background: EDKRGBA, largeText: Bool = false) -> Bool {
        contrastRatio(with: background) >= (largeText ? 3.0 : 4.5)
    }

    public static let white = EDKRGBA(red: 1, green: 1, blue: 1, alpha: 1)
    public static let clear = EDKRGBA(red: 0, green: 0, blue: 0, alpha: 0)

    #if canImport(SwiftUI)
    public var swiftUIColor: Color {
        Color(red: red, green: green, blue: blue, opacity: alpha)
    }
    #endif
}
