// DesignCalc: color contrast, print sizes and rem for people who prepare
// graphics and websites. The formulas match the calculators on
// https://arteontools.com. MIT licence.

import Foundation

/// A color with red, green and blue channels from 0 to 255.
public struct RGBColor: Equatable, Sendable {
    public let red: UInt8
    public let green: UInt8
    public let blue: UInt8

    public init(red: UInt8, green: UInt8, blue: UInt8) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    /// Reads `#1d4ed8`, `1D4ED8` and the short form `fff`. Returns nil for anything else.
    public init?(hex text: String) {
        var hex = Substring(text.trimmingCharacters(in: .whitespaces))
        if hex.hasPrefix("#") { hex = hex.dropFirst() }
        guard hex.count == 3 || hex.count == 6,
              hex.allSatisfy({ $0.isASCII && $0.isHexDigit }) else { return nil }
        let digits = hex.count == 3 ? hex.flatMap { [$0, $0] } : Array(hex)
        func channel(_ index: Int) -> UInt8 {
            UInt8(String(digits[index...index + 1]), radix: 16) ?? 0
        }
        self.init(red: channel(0), green: channel(2), blue: channel(4))
    }

    /// Relative luminance according to WCAG 2, from 0 to 1.
    public var luminance: Double {
        func linear(_ channel: UInt8) -> Double {
            let value = Double(channel) / 255
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }
}

/// WCAG level for a contrast ratio.
public enum ContrastLevel: String, Sendable {
    case aaa = "AAA"
    case aa = "AA"
    case fail = "fail"
}

/// A unit of length for print.
public enum PrintUnit: String, CaseIterable, Sendable {
    case millimeter = "mm"
    case centimeter = "cm"
    case inch = "in"
    case point = "pt"

    /// Length of one unit in millimeters.
    public var millimeters: Double {
        switch self {
        case .millimeter: return 1
        case .centimeter: return 10
        case .inch: return 25.4
        case .point: return 25.4 / 72
        }
    }
}

/// Errors for values that cannot be calculated.
public enum DesignCalcError: Error, Equatable {
    /// A number is not finite or not in the range above 0 and up to 1,000,000.
    case outOfRange(String)
    /// The print is smaller than one pixel.
    case tooSmall
}

public enum DesignCalc {
    /// Largest number accepted for sizes, DPI and pixels.
    public static let maximum = 1_000_000.0

    /// WCAG contrast ratio of two colors, from 1 to 21. The order does not matter.
    public static func contrastRatio(_ first: RGBColor, _ second: RGBColor) -> Double {
        let a = first.luminance + 0.05
        let b = second.luminance + 0.05
        return max(a, b) / min(a, b)
    }

    /// Level for normal text (4.5:1 for AA, 7:1 for AAA) and large text
    /// (3:1 for AA, 4.5:1 for AAA).
    public static func contrastLevels(_ text: RGBColor, _ background: RGBColor)
        -> (normal: ContrastLevel, large: ContrastLevel) {
        let ratio = contrastRatio(text, background)
        func level(_ aa: Double, _ aaa: Double) -> ContrastLevel {
            ratio >= aaa ? .aaa : ratio >= aa ? .aa : .fail
        }
        return (level(4.5, 7), level(3, 4.5))
    }

    /// The ratio as text such as `4.54:1`. It is cut, not rounded, so a failing
    /// pair never shows 4.50.
    public static func formatRatio(_ ratio: Double) -> String {
        String(format: "%.2f:1", ((ratio * 100) + 0.0001).rounded(.down) / 100)
    }

    /// Whole pixels that a print of the given size needs at `dpi`.
    public static func printPixels(width: Double, height: Double, unit: PrintUnit, dpi: Double)
        throws -> (width: Int, height: Int) {
        try check(width, "width")
        try check(height, "height")
        try check(dpi, "dpi")
        let w = (width * unit.millimeters / 25.4 * dpi).rounded()
        let h = (height * unit.millimeters / 25.4 * dpi).rounded()
        guard w >= 1, h >= 1 else { throw DesignCalcError.tooSmall }
        return (Int(w), Int(h))
    }

    /// Print size of an image of `width` x `height` pixels at `dpi`, in `unit`.
    public static func printSize(width: Double, height: Double, dpi: Double, unit: PrintUnit = .centimeter)
        throws -> (width: Double, height: Double) {
        try check(width, "width")
        try check(height, "height")
        try check(dpi, "dpi")
        let factor = 25.4 / unit.millimeters / dpi
        return (width * factor, height * factor)
    }

    /// Pixels in rem. The base is the root font size, 16 px in browsers by default.
    public static func pxToRem(_ pixels: Double, base: Double = 16) throws -> Double {
        try check(pixels, "pixels")
        try check(base, "base")
        return pixels / base
    }

    private static func check(_ value: Double, _ name: String) throws {
        guard value.isFinite, value > 0, value <= maximum else {
            throw DesignCalcError.outOfRange(name)
        }
    }
}
