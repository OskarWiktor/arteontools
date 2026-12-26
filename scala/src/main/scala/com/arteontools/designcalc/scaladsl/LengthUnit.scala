package com.arteontools.designcalc.scaladsl

/** Unit of length on paper. */
sealed abstract class LengthUnit(millimeters: Double) {

  /** The number of pixels that a print of this length needs, rounded to a whole number. Both values must be above 0. */
  def toPixels(length: Double, dpi: Double): Long = {
    requirePositive(length, "length")
    requirePositive(dpi, "dpi")
    math.floor(length * millimeters / LengthUnit.MillimetersPerInch * dpi + 0.5).toLong
  }

  /** The length that the pixels take on paper. Both values must be above 0. */
  def fromPixels(pixels: Double, dpi: Double): Double = {
    requirePositive(pixels, "pixels")
    requirePositive(dpi, "dpi")
    pixels / dpi * LengthUnit.MillimetersPerInch / millimeters
  }
}

object LengthUnit {
  private val MillimetersPerInch = 25.4

  case object Millimeter extends LengthUnit(1.0)
  case object Centimeter extends LengthUnit(10.0)
  case object Inch extends LengthUnit(25.4)

  /** Typographic point, 1/72 inch. */
  case object Point extends LengthUnit(25.4 / 72)
}
