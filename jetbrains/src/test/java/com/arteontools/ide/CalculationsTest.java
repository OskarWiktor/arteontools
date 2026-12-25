package com.arteontools.ide;

import org.junit.Test;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertTrue;

public class CalculationsTest {
    private static final BigDecimal ROOT = BigDecimal.valueOf(16);

    @Test
    public void convertsPixels() {
        assertEquals("margin: 1rem -0.5rem 0rem .a", CssUnits.pxToRem("margin: 16px -8px 0px .a", ROOT));
        assertEquals("1.5rem;0.9375rem;0.0313rem", CssUnits.pxToRem("24PX;15.0px;.5px", ROOT));
        assertEquals("calc(100% - 1.25rem)", CssUnits.pxToRem("calc(100% - 20px)", ROOT));
        assertEquals("1.6rem", CssUnits.pxToRem("16px", BigDecimal.TEN));
        assertEquals("Größe:1rem;字:2rem", CssUnits.pxToRem("Größe:16px;字:32px", ROOT));
    }

    @Test
    public void leavesOtherTextAlone() {
        for (String text : List.of("", "px", "16 px", "16pxx", ".col-16px", "--gap-16px", "#12px", "a16px", "img-20px.png",
                "20px.png", "16rem", "1e3px", "16px-wide", "$16", "1.2.3px")) {
            assertEquals(text, CssUnits.pxToRem(text, ROOT));
        }
    }

    @Test
    public void convertsRem() {
        assertEquals("16px 24px -8px 0px", CssUnits.remToPx("1rem 1.5rem -.5rem 0rem", ROOT));
        assertEquals("1em 16px", CssUnits.remToPx("1em 16px", ROOT));
        assertEquals("100px", CssUnits.remToPx(CssUnits.pxToRem("100px", ROOT), ROOT));
    }

    @Test
    public void findsTheLengthAtTheCaret() {
        String line = "padding: 16px 24px;";
        assertEquals("16px", at(line, 9));
        assertEquals("16px", at(line, 13));
        assertEquals("24px", at(line, 14));
        assertEquals("", at(line, 3));
        assertEquals("", at("", 0));
    }

    @Test
    public void readsColors() {
        assertEquals(List.of("#1d4ed8", "#ffffff"), ColorContrast.colorsIn("color:#1D4ED8;background:#fff;"));
        assertEquals(List.of(), ColorContrast.colorsIn("#12345 #1234 #ggg #fffx #11223344 #header-abc"));
    }

    @Test
    public void ratesContrast() {
        assertEquals("21.00:1", ColorContrast.format(ColorContrast.ratio("#000000", "#ffffff")));
        assertEquals("1.00:1", ColorContrast.format(ColorContrast.ratio("#abcdef", "#abcdef")));
        assertEquals("4.54:1", ColorContrast.format(ColorContrast.ratio("#767676", "#ffffff")));
        assertEquals("4.47:1", ColorContrast.format(ColorContrast.ratio("#777777", "#ffffff")));
        assertTrue(CheckContrastAction.describe("#767676 #fff").contains("Passes WCAG AA for any text and AAA for large"));
        assertTrue(CheckContrastAction.describe("#777 #fff").contains("only for large text"));
        assertTrue(CheckContrastAction.describe("#ccc #fff").contains("Fails"));
        assertTrue(CheckContrastAction.describe("#000 #fff").contains("AAA for any text"));
        for (String wrong : List.of("", "#fff", "#fff #000 #111", "red blue")) {
            assertTrue(CheckContrastAction.describe(wrong).startsWith("Select a fragment"));
        }
    }

    private static String at(String line, int offset) {
        int[] found = CssUnits.lengthAt(line, offset, true);
        return found == null ? "" : line.substring(found[0], found[1]);
    }
}
