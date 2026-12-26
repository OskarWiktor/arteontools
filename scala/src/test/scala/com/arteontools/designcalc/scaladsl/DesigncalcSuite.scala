package com.arteontools.designcalc.scaladsl

import munit.FunSuite

class DesigncalcSuite extends FunSuite {

  private def color(text: String) = Color.fromHex(text).getOrElse(fail(s"$text is not a color"))
  private def contrast(first: String, second: String) = Contrast(color(first), color(second))

  test("contrast of known pairs") {
    assertEquals(contrast("000", "fff").label, "21.00:1")
    assertEquals(contrast("#1d4ed8", "1D4ED8").label, "1.00:1")
    assertEquals(contrast("#777777", "#ffffff").label, "4.47:1")
    assertEquals(contrast("#767676", "#ffffff").label, "4.54:1")
    assertEqualsDouble(contrast("fff", "777").ratio, 4.478089453577214, 1e-12)
    assertEquals(contrast("1d4ed8", "fff").ratio, contrast("fff", "1d4ed8").ratio)
  }

  test("levels") {
    def levels(first: String) = { val pair = contrast(first, "fff"); (pair.normalText, pair.largeText) }
    assertEquals[(Level, Level), (Level, Level)](levels("777"), (Level.Fail, Level.AA))
    assertEquals[(Level, Level), (Level, Level)](levels("767676"), (Level.AA, Level.AAA))
    assertEquals[(Level, Level), (Level, Level)](levels("000"), (Level.AAA, Level.AAA))
    assertEquals[(Level, Level), (Level, Level)](levels("bbb"), (Level.Fail, Level.Fail))
  }

  test("reads and prints colors") {
    assertEquals(color("#1D4ED8"), Color(29, 78, 216))
    assertEquals(color("f0a"), Color(255, 0, 170))
    assertEquals(Color(0, 0, 10).hex, "#00000a")
  }

  test("rejects wrong colors") {
    for (text <- List("", "#", "ff", "ffff", "#12345g", "##fff", "-12345", "+12345", " fff", "fff\n", "red", "١٢٣", "1d4ed8ff"))
      assertEquals(Color.fromHex(text), None, text)
    intercept[IllegalArgumentException](Color(256, 0, 0))
    intercept[IllegalArgumentException](Color(0, -1, 0))
  }

  test("print sizes") {
    assertEquals(LengthUnit.Millimeter.toPixels(210, dpi = 300), 2480L)
    assertEquals(LengthUnit.Centimeter.toPixels(29.7, dpi = 300), 3508L)
    assertEquals(LengthUnit.Inch.toPixels(8.5, dpi = 300), 2550L)
    assertEquals(LengthUnit.Point.toPixels(72, dpi = 300), 300L)
    assertEqualsDouble(LengthUnit.Inch.fromPixels(2550, dpi = 300), 8.5, 1e-12)
    assertEqualsDouble(LengthUnit.Centimeter.fromPixels(3000, dpi = 300), 25.4, 1e-12)
    assertEqualsDouble(LengthUnit.Millimeter.fromPixels(2480, dpi = 300), 209.97, 0.01)
  }

  test("rem units") {
    assertEquals(Rem.fromPixels(24), 1.5)
    assertEquals(Rem.fromPixels(24, base = 10), 2.4)
    assertEquals(Rem.toPixels(1.5), 24.0)
  }

  test("rejects wrong numbers") {
    for (value <- List(0.0, -1.0, Double.NaN, Double.PositiveInfinity)) {
      intercept[IllegalArgumentException](Rem.fromPixels(value))
      intercept[IllegalArgumentException](Rem.toPixels(1, base = value))
      intercept[IllegalArgumentException](LengthUnit.Inch.toPixels(1, dpi = value))
      intercept[IllegalArgumentException](LengthUnit.Inch.fromPixels(value, dpi = 300))
    }
  }
}
