package com.arteontools.designcalc.scaladsl

/** Pixels and rem units in CSS. */
object Rem {

  /** Font size of the page in browsers unless the user or the site changes it. */
  val DefaultBase: Double = 16.0

  /** Converts pixels to rem. The base is the font size of the page in pixels. Both values must be above 0. */
  def fromPixels(pixels: Double, base: Double = DefaultBase): Double = {
    requirePositive(pixels, "pixels")
    requirePositive(base, "base")
    pixels / base
  }

  /** Converts rem to pixels. The base is the font size of the page in pixels. Both values must be above 0. */
  def toPixels(rem: Double, base: Double = DefaultBase): Double = {
    requirePositive(rem, "rem")
    requirePositive(base, "base")
    rem * base
  }
}
