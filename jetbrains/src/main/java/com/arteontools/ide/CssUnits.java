package com.arteontools.ide;

import java.math.BigDecimal;
import java.math.MathContext;
import java.math.RoundingMode;
import java.util.function.UnaryOperator;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Converts pixel and rem values inside CSS text. */
final class CssUnits {
    private static final int DECIMALS = 4;
    private static final Pattern PX = lengthPattern("px");
    private static final Pattern REM = lengthPattern("rem");

    private CssUnits() {
    }

    static String pxToRem(String css, BigDecimal rootSize) {
        return convert(css, PX, "rem", value -> value.divide(rootSize, MathContext.DECIMAL64));
    }

    static String remToPx(String css, BigDecimal rootSize) {
        return convert(css, REM, "px", value -> value.multiply(rootSize));
    }

    /** Returns the start and end of the length that touches the offset, or null when there is none. */
    static int[] lengthAt(String line, int offset, boolean px) {
        Matcher matcher = (px ? PX : REM).matcher(line);
        while (matcher.find()) {
            if (matcher.start() <= offset && offset <= matcher.end()) {
                return new int[]{matcher.start(), matcher.end()};
            }
        }
        return null;
    }

    /** A number with the unit that is not a part of a longer name, a hex colour or another number. */
    private static Pattern lengthPattern(String unit) {
        return Pattern.compile("(?<![\\w.#-])([+-]?(?:\\d+\\.?\\d*|\\.\\d+))" + unit + "(?![\\w.-])",
                Pattern.CASE_INSENSITIVE);
    }

    private static String convert(String css, Pattern pattern, String unit, UnaryOperator<BigDecimal> change) {
        return pattern.matcher(css).replaceAll(match -> {
            BigDecimal result = change.apply(new BigDecimal(match.group(1))).setScale(DECIMALS, RoundingMode.HALF_UP);
            return result.stripTrailingZeros().toPlainString() + unit;
        });
    }
}
