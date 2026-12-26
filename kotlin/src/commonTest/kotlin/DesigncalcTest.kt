package com.arteontools.designcalc

import com.arteontools.designcalc.Contrast.Level
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class DesigncalcTest {

    private fun contrast(first: String, second: String) = Contrast.between(Color.hex(first), Color.hex(second))

    @Test
    fun contrastOfKnownPairs() {
        assertEquals("21.00:1", contrast("000", "fff").toString())
        assertEquals("1.00:1", contrast("#1d4ed8", "1D4ED8").toString())
        assertEquals("4.47:1", contrast("#777777", "#ffffff").toString())
        assertEquals("4.54:1", contrast("#767676", "#ffffff").toString())
        assertEquals(4.478089453577214, contrast("fff", "777").ratio, 1e-12)
        assertEquals(contrast("1d4ed8", "fff").ratio, contrast("fff", "1d4ed8").ratio)
    }

    @Test
    fun levels() {
        assertEquals(Level.FAIL to Level.AA, contrast("777", "fff").run { normalText to largeText })
        assertEquals(Level.AA to Level.AAA, contrast("767676", "fff").run { normalText to largeText })
        assertEquals(Level.AAA to Level.AAA, contrast("000", "fff").run { normalText to largeText })
        assertEquals(Level.FAIL to Level.FAIL, contrast("bbb", "fff").run { normalText to largeText })
    }

    @Test
    fun readsAndPrintsColors() {
        assertEquals(Color(29, 78, 216), Color.hex("#1D4ED8"))
        assertEquals(Color(255, 0, 170), Color.hex("f0a"))
        assertEquals("#00000a", Color(0, 0, 10).toString())
    }

    @Test
    fun rejectsWrongColors() {
        for (text in listOf("", "#", "ff", "ffff", "#12345g", "##fff", "-12345", "+12345", " fff", "red", "١٢٣", "1d4ed8ff")) {
            assertFailsWith<IllegalArgumentException>(text) { Color.hex(text) }
        }
        assertFailsWith<IllegalArgumentException> { Color(256, 0, 0) }
        assertFailsWith<IllegalArgumentException> { Color(0, -1, 0) }
    }

    @Test
    fun printSizes() {
        assertEquals(2480, LengthUnit.MILLIMETER.toPixels(210.0, 300.0))
        assertEquals(3508, LengthUnit.CENTIMETER.toPixels(29.7, 300.0))
        assertEquals(2550, LengthUnit.INCH.toPixels(8.5, 300.0))
        assertEquals(300, LengthUnit.POINT.toPixels(72.0, 300.0))
        assertEquals(8.5, LengthUnit.INCH.fromPixels(2550.0, 300.0), 1e-12)
        assertEquals(209.97, LengthUnit.MILLIMETER.fromPixels(2480.0, 300.0), 0.01)
    }

    @Test
    fun remUnits() {
        assertEquals(1.5, Rem.fromPixels(24.0))
        assertEquals(2.4, Rem.fromPixels(24.0, 10.0))
        assertEquals(24.0, Rem.toPixels(1.5))
    }

    @Test
    fun rejectsWrongNumbers() {
        for (value in listOf(0.0, -1.0, Double.NaN, Double.POSITIVE_INFINITY)) {
            assertFailsWith<IllegalArgumentException> { Rem.fromPixels(value) }
            assertFailsWith<IllegalArgumentException> { Rem.toPixels(1.0, value) }
            assertFailsWith<IllegalArgumentException> { LengthUnit.INCH.toPixels(1.0, value) }
            assertFailsWith<IllegalArgumentException> { LengthUnit.INCH.fromPixels(value, 300.0) }
        }
    }
}
