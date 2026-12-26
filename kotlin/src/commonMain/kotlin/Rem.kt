package com.arteontools.designcalc

/** Pixels and rem units in CSS. */
public object Rem {

    /** Font size of the page in browsers unless the user or the site changes it. */
    public const val DEFAULT_BASE: Double = 16.0

    /**
     * Converts pixels to rem. The [base] is the font size of the page in pixels.
     *
     * @throws IllegalArgumentException when a value is not a finite number above 0
     */
    public fun fromPixels(pixels: Double, base: Double = DEFAULT_BASE): Double =
        positive(pixels, "pixels") / positive(base, "base")

    /**
     * Converts rem to pixels. The [base] is the font size of the page in pixels.
     *
     * @throws IllegalArgumentException when a value is not a finite number above 0
     */
    public fun toPixels(rem: Double, base: Double = DEFAULT_BASE): Double =
        positive(rem, "rem") * positive(base, "base")
}
