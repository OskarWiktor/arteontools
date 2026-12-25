package com.arteontools.designcalc;

/** Unit of length on paper. */
public enum LengthUnit {
  /** Millimeter. */
  MILLIMETER(1),
  /** Centimeter. */
  CENTIMETER(10),
  /** Inch, 25.4 mm. */
  INCH(25.4),
  /** Typographic point, 1/72 inch. */
  POINT(25.4 / 72);

  private final double millimeters;

  LengthUnit(double millimeters) {
    this.millimeters = millimeters;
  }

  /**
   * Returns the number of pixels that a print needs.
   *
   * @param length length on paper in this unit
   * @param dpi resolution of the print
   * @return pixels rounded to a whole number
   * @throws IllegalArgumentException when a value is not a finite number above 0
   */
  public long toPixels(double length, double dpi) {
    return Math.round(
        Checks.positive(length, "length") * millimeters / INCH.millimeters
            * Checks.positive(dpi, "dpi"));
  }

  /**
   * Returns the length that pixels take on paper.
   *
   * @param pixels number of pixels
   * @param dpi resolution of the print
   * @return length on paper in this unit
   * @throws IllegalArgumentException when a value is not a finite number above 0
   */
  public double fromPixels(double pixels, double dpi) {
    return Checks.positive(pixels, "pixels") / Checks.positive(dpi, "dpi")
        * INCH.millimeters / millimeters;
  }
}
