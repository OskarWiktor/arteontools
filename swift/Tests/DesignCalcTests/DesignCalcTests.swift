import XCTest
@testable import DesignCalc

final class DesignCalcTests: XCTestCase {
    private func color(_ hex: String) -> RGBColor {
        guard let value = RGBColor(hex: hex) else {
            XCTFail("\(hex) should be a color")
            return RGBColor(red: 0, green: 0, blue: 0)
        }
        return value
    }

    func testReadsColors() {
        XCTAssertEqual(RGBColor(hex: "#1d4ed8"), RGBColor(red: 29, green: 78, blue: 216))
        XCTAssertEqual(RGBColor(hex: "FFF"), RGBColor(red: 255, green: 255, blue: 255))
        XCTAssertEqual(RGBColor(hex: " #abc "), RGBColor(red: 170, green: 187, blue: 204))
    }

    func testRejectsWrongColors() {
        for text in ["", "#", "#12345", "1234567", "red", "#ggg", "#ff ff", "１２３", "#fé0"] {
            XCTAssertNil(RGBColor(hex: text), text)
        }
    }

    func testKnownContrasts() {
        XCTAssertEqual(DesignCalc.contrastRatio(color("000"), color("fff")), 21, accuracy: 1e-12)
        XCTAssertEqual(DesignCalc.contrastRatio(color("fff"), color("fff")), 1, accuracy: 1e-12)
        XCTAssertEqual(DesignCalc.formatRatio(DesignCalc.contrastRatio(color("#767676"), color("#ffffff"))), "4.54:1")
        XCTAssertEqual(DesignCalc.formatRatio(DesignCalc.contrastRatio(color("#ffffff"), color("#1d4ed8"))), "6.70:1")
        XCTAssertEqual(DesignCalc.contrastRatio(color("#1d4ed8"), color("fff")),
                       DesignCalc.contrastRatio(color("fff"), color("#1d4ed8")), accuracy: 1e-12)
    }

    func testLevels() {
        let blue = DesignCalc.contrastLevels(color("#ffffff"), color("#1d4ed8"))
        XCTAssertEqual(blue.normal, .aa)
        XCTAssertEqual(blue.large, .aaa)
        let grey = DesignCalc.contrastLevels(color("#777777"), color("#ffffff"))
        XCTAssertEqual(grey.normal, .fail)
        XCTAssertEqual(grey.large, .aa)
        XCTAssertEqual(DesignCalc.contrastLevels(color("fff"), color("fff")).normal, .fail)
    }

    func testPrintPixels() throws {
        let a4 = try DesignCalc.printPixels(width: 21, height: 29.7, unit: .centimeter, dpi: 300)
        XCTAssertEqual(a4.width, 2480)
        XCTAssertEqual(a4.height, 3508)
        let letter = try DesignCalc.printPixels(width: 8.5, height: 11, unit: .inch, dpi: 300)
        XCTAssertEqual(letter.width, 2550)
        XCTAssertEqual(letter.height, 3300)
        let points = try DesignCalc.printPixels(width: 72, height: 72, unit: .point, dpi: 96)
        XCTAssertEqual(points.width, 96)
        let card = try DesignCalc.printPixels(width: 85, height: 55, unit: .millimeter, dpi: 300)
        XCTAssertEqual(card.width, 1004)
        XCTAssertEqual(card.height, 650)
    }

    func testPrintSize() throws {
        let size = try DesignCalc.printSize(width: 3000, height: 2000, dpi: 300)
        XCTAssertEqual(size.width, 25.4, accuracy: 1e-9)
        let inches = try DesignCalc.printSize(width: 3000, height: 2000, dpi: 300, unit: .inch)
        XCTAssertEqual(inches.width, 10, accuracy: 1e-9)
        XCTAssertEqual(inches.height, 2000.0 / 300, accuracy: 1e-9)
    }

    func testRem() throws {
        XCTAssertEqual(try DesignCalc.pxToRem(18), 1.125)
        XCTAssertEqual(try DesignCalc.pxToRem(15, base: 10), 1.5)
    }

    func testRejectsWrongNumbers() {
        for value in [0, -1, .nan, .infinity, 2_000_000] as [Double] {
            XCTAssertThrowsError(try DesignCalc.pxToRem(value))
            XCTAssertThrowsError(try DesignCalc.printSize(width: 100, height: 100, dpi: value))
            XCTAssertThrowsError(try DesignCalc.printPixels(width: value, height: 1, unit: .millimeter, dpi: 300))
        }
        XCTAssertThrowsError(try DesignCalc.printPixels(width: 0.001, height: 0.001, unit: .millimeter, dpi: 1)) {
            XCTAssertEqual($0 as? DesignCalcError, .tooSmall)
        }
    }
}
