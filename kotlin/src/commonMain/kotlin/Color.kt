package com.arteontools.designcalc

import kotlin.math.pow

/** An opaque sRGB color with channels from 0 to 255. */
public data class Color(val red: Int, val green: Int, val blue: Int) {

    init {
        for (channel in listOf(red, green, blue)) {
            require(channel in 0..255) { "A color channel must be from 0 to 255, not $channel" }
        }
    }

    internal fun luminance(): Double = 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)

    /** Returns the color in the form `#1d4ed8`. */
    override fun toString(): String =
        "#" + listOf(red, green, blue).joinToString("") { it.toString(16).padStart(2, '0') }

    public companion object {

        /**
         * Reads `#1d4ed8`, `1D4ED8` or the short form `fff`.
         *
         * @throws IllegalArgumentException when the text is not a color
         */
        public fun hex(text: String): Color {
            val digits = text.removePrefix("#")
            require(digits.length in setOf(3, 6) && digits.all { it in '0'..'9' || it in 'a'..'f' || it in 'A'..'F' }) {
                "\"$text\" is not a color. Write it like #1d4ed8 or fff."
            }
            val full = if (digits.length == 3) digits.map { "$it$it" }.joinToString("") else digits
            val (red, green, blue) = full.chunked(2).map { it.toInt(16) }
            return Color(red, green, blue)
        }
    }
}

private fun linear(channel: Int): Double {
    val value = channel / 255.0
    return if (value <= 0.04045) value / 12.92 else ((value + 0.055) / 1.055).pow(2.4)
}
