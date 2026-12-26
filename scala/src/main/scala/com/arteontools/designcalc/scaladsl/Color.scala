package com.arteontools.designcalc.scaladsl

/** An opaque sRGB color with channels from 0 to 255. */
final case class Color(red: Int, green: Int, blue: Int) {
  List(red, green, blue).foreach { channel =>
    require(channel >= 0 && channel <= 255, s"A color channel must be from 0 to 255, not $channel")
  }

  private[scaladsl] def luminance: Double =
    0.2126 * Color.linear(red) + 0.7152 * Color.linear(green) + 0.0722 * Color.linear(blue)

  /** The color in the form `#1d4ed8`. */
  def hex: String = f"#$red%02x$green%02x$blue%02x"
}

object Color {
  private val HexDigits = "#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})".r

  /** Reads `#1d4ed8`, `1D4ED8` or the short form `fff`. Returns `None` when the text is not a color. */
  def fromHex(text: String): Option[Color] = text match {
    case HexDigits(digits) =>
      val full = if (digits.length == 3) digits.flatMap(digit => s"$digit$digit") else digits
      val channels = full.grouped(2).map(Integer.parseInt(_, 16)).toList
      Some(Color(channels(0), channels(1), channels(2)))
    case _ => None
  }

  private def linear(channel: Int): Double = {
    val value = channel / 255.0
    if (value <= 0.04045) value / 12.92 else math.pow((value + 0.055) / 1.055, 2.4)
  }
}
