package com.arteontools.designcalc;

import java.util.Locale;
import java.util.Objects;

/** Contrast of two colors according to WCAG 2. */
public final class Contrast {

  private static final double NORMAL_TEXT_AA = 4.5;
  private static final double NORMAL_TEXT_AAA = 7;
  private static final double LARGE_TEXT_AA = 3;
  private static final double LARGE_TEXT_AAA = 4.5;

  private final double ratio;

  private Contrast(double ratio) {
    this.ratio = ratio;
  }

  /**
   * Calculates the contrast. The order of the colors does not matter.
   *
   * @param first text or background color
   * @param second the other color
   * @return the contrast of the two colors
   */
  public static Contrast between(Color first, Color second) {
    Objects.requireNonNull(first, "first");
    Objects.requireNonNull(second, "second");
    double a = first.luminance() + 0.05;
    double b = second.luminance() + 0.05;
    return new Contrast(Math.max(a, b) / Math.min(a, b));
  }

  /**
   * Returns the exact ratio.
   *
   * @return a number from 1 to 21
   */
  public double ratio() {
    return ratio;
  }

  /**
   * Returns the level for normal text.
   *
   * @return AAA from 7:1, AA from 4.5:1, otherwise FAIL
   */
  public Level normalText() {
    return level(NORMAL_TEXT_AA, NORMAL_TEXT_AAA);
  }

  /**
   * Returns the level for large text: 24 px or more, or bold from about 18.7 px.
   *
   * @return AAA from 4.5:1, AA from 3:1, otherwise FAIL
   */
  public Level largeText() {
    return level(LARGE_TEXT_AA, LARGE_TEXT_AAA);
  }

  private Level level(double aa, double aaa) {
    if (ratio >= aaa) {
      return Level.AAA;
    }
    return ratio >= aa ? Level.AA : Level.FAIL;
  }

  /**
   * Returns the ratio with two decimals, for example {@code 4.54:1}. The number is cut, not
   * rounded, so a pair that fails never looks like 4.50:1.
   *
   * @return the ratio as text
   */
  @Override
  public String toString() {
    long hundredths = (long) Math.floor(ratio * 100 + 0.0001);
    return String.format(Locale.ROOT, "%d.%02d:1", hundredths / 100, hundredths % 100);
  }

  /** Level of a color pair in WCAG 2. */
  public enum Level {
    /** The contrast is too low. */
    FAIL,
    /** The contrast meets level AA. */
    AA,
    /** The contrast meets level AAA. */
    AAA
  }
}
