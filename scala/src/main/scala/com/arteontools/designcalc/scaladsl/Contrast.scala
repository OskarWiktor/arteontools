package com.arteontools.designcalc.scaladsl

/** Contrast of two colors according to WCAG 2. The order of the colors does not matter. */
final case class Contrast(first: Color, second: Color) {

  /** A number from 1 to 21. */
  val ratio: Double = {
    val a = first.luminance + 0.05
    val b = second.luminance + 0.05
    math.max(a, b) / math.min(a, b)
  }

  /** Level for normal text: AAA from 7:1, AA from 4.5:1, otherwise Fail. */
  def normalText: Level = level(aa = 4.5, aaa = 7.0)

  /** Level for large text, 24 px or more, or bold from about 18.7 px: AAA from 4.5:1, AA from 3:1, otherwise Fail. */
  def largeText: Level = level(aa = 3.0, aaa = 4.5)

  /**
   * The ratio with two decimals, for example `4.54:1`. The number is cut, not rounded, so a pair that fails never looks
   * like 4.50:1.
   */
  def label: String = {
    val hundredths = math.floor(ratio * 100 + 0.0001).toInt
    f"${hundredths / 100}.${hundredths % 100}%02d:1"
  }

  private def level(aa: Double, aaa: Double): Level =
    if (ratio >= aaa) Level.AAA else if (ratio >= aa) Level.AA else Level.Fail
}

/** Level of a color pair in WCAG 2. */
sealed trait Level

object Level {
  case object Fail extends Level
  case object AA extends Level
  case object AAA extends Level
}
