package com.arteontools.designcalc

import kotlin.math.floor

private const val MILLIMETERS_PER_INCH = 25.4

/** Unit of length on paper. */
public enum class LengthUnit(private val millimeters: Double) {
    MILLIMETER(1.0),
    CENTIMETER(10.0),
    INCH(MILLIMETERS_PER_INCH),

    /** Typographic point, 1/72 inch. */
    POINT(MILLIMETERS_PER_INCH / 72);

    /**
     * Returns the number of pixels that a print of this [length] needs, rounded to a whole number.
     *
     * @throws IllegalArgumentException when a value is not a finite number above 0
     */
    public fun toPixels(length: Double, dpi: Double): Long =
        floor(positive(length, "length") * millimeters / MILLIMETERS_PER_INCH * positive(dpi, "dpi") + 0.5).toLong()

    /**
     * Returns the length that [pixels] take on paper.
     *
     * @throws IllegalArgumentException when a value is not a finite number above 0
     */
    public fun fromPixels(pixels: Double, dpi: Double): Double =
        positive(pixels, "pixels") / positive(dpi, "dpi") * MILLIMETERS_PER_INCH / millimeters
}

internal fun positive(value: Double, name: String): Double {
    require(value > 0 && value.isFinite()) { "$name must be a number above 0, not $value" }
    return value
}
