package com.arteontools.designcalc;

import java.util.Locale;
import java.util.regex.Pattern;

/** An opaque sRGB color. */
public final class Color {

  private static final Pattern HEX = Pattern.compile("#?(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{6})");

  private final int red;
  private final int green;
  private final int blue;

  private Color(int red, int green, int blue) {
    this.red = red;
    this.green = green;
    this.blue = blue;
  }

  /**
   * Creates a color from its channels.
   *
   * @param red from 0 to 255
   * @param green from 0 to 255
   * @param blue from 0 to 255
   * @return the color
   * @throws IllegalArgumentException when a channel is out of range
   */
  public static Color rgb(int red, int green, int blue) {
    return new Color(channel(red), channel(green), channel(blue));
  }

  /**
   * Reads {@code #1d4ed8}, {@code 1D4ED8} or the short form {@code fff}.
   *
   * @param text the color
   * @return the color
   * @throws IllegalArgumentException when the text is not a color or is null
   */
  public static Color hex(String text) {
    if (text == null || !HEX.matcher(text).matches()) {
      throw new IllegalArgumentException(
          "\"" + text + "\" is not a color. Write it like #1d4ed8 or fff.");
    }
    String digits = text.startsWith("#") ? text.substring(1) : text;
    int value = Integer.parseInt(digits, 16);
    if (digits.length() == 3) {
      return new Color((value >> 8) * 17, (value >> 4 & 15) * 17, (value & 15) * 17);
    }
    return new Color(value >> 16, value >> 8 & 255, value & 255);
  }

  private static int channel(int value) {
    if (value < 0 || value > 255) {
      throw new IllegalArgumentException("A color channel must be from 0 to 255, not " + value);
    }
    return value;
  }

  double luminance() {
    return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue);
  }

  private static double linear(int channel) {
    double value = channel / 255.0;
    return value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
  }

  @Override
  public boolean equals(Object other) {
    if (!(other instanceof Color)) {
      return false;
    }
    Color color = (Color) other;
    return red == color.red && green == color.green && blue == color.blue;
  }

  @Override
  public int hashCode() {
    return red << 16 | green << 8 | blue;
  }

  /**
   * Returns the color in the form {@code #1d4ed8}.
   *
   * @return the color as text
   */
  @Override
  public String toString() {
    return String.format(Locale.ROOT, "#%06x", hashCode());
  }
}
