package com.arteontools.designcalc

import kotlin.math.floor

/** Contrast of two colors according to WCAG 2. The [ratio] is a number from 1 to 21. */
public class Contrast private constructor(public val ratio: Double) {

    /** Level for normal text: AAA from 7:1, AA from 4.5:1, otherwise FAIL. */
    public val normalText: Level get() = level(aa = 4.5, aaa = 7.0)

    /** Level for large text, 24 px or more, or bold from about 18.7 px: AAA from 4.5:1, AA from 3:1, otherwise FAIL. */
    public val largeText: Level get() = level(aa = 3.0, aaa = 4.5)

    private fun level(aa: Double, aaa: Double): Level = when {
        ratio >= aaa -> Level.AAA
        ratio >= aa -> Level.AA
        else -> Level.FAIL
    }

    /**
     * Returns the ratio with two decimals, for example `4.54:1`. The number is cut, not rounded, so a pair that fails
     * never looks like 4.50:1.
     */
    override fun toString(): String {
        val hundredths = floor(ratio * 100 + 0.0001).toInt()
        return "${hundredths / 100}.${(hundredths % 100).toString().padStart(2, '0')}:1"
    }

    /** Level of a color pair in WCAG 2. */
    public enum class Level { FAIL, AA, AAA }

    public companion object {

        /** Calculates the contrast. The order of the colors does not matter. */
        public fun between(first: Color, second: Color): Contrast {
            val a = first.luminance() + 0.05
            val b = second.luminance() + 0.05
            return Contrast(maxOf(a, b) / minOf(a, b))
        }
    }
}
