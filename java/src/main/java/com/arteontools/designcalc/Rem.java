package com.arteontools.designcalc;

/** Pixels and rem units in CSS. */
public final class Rem {

  /** Font size of the page in browsers unless the user or the site changes it. */
  public static final double DEFAULT_BASE = 16;

  private Rem() {}

  /**
   * Converts pixels to rem with the default base of 16 px.
   *
   * @param pixels size in pixels
   * @return size in rem
   * @throws IllegalArgumentException when the value is not a finite number above 0
   */
  public static double fromPixels(double pixels) {
    return fromPixels(pixels, DEFAULT_BASE);
  }

  /**
   * Converts pixels to rem.
   *
   * @param pixels size in pixels
   * @param base font size of the page in pixels
   * @return size in rem
   * @throws IllegalArgumentException when a value is not a finite number above 0
   */
  public static double fromPixels(double pixels, double base) {
    return Checks.positive(pixels, "pixels") / Checks.positive(base, "base");
  }

  /**
   * Converts rem to pixels.
   *
   * @param rem size in rem
   * @param base font size of the page in pixels
   * @return size in pixels
   * @throws IllegalArgumentException when a value is not a finite number above 0
   */
  public static double toPixels(double rem, double base) {
    return Checks.positive(rem, "rem") * Checks.positive(base, "base");
  }
}
