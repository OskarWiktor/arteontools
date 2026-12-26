package com.arteontools.colorcontrast;

import java.util.Locale;

/** The contrast of one text color on one background in one theme. */
final class PairResult {
    final boolean passed;
    private final String text;
    private final String background;
    private final Theme theme;
    private final double ratio;

    PairResult(String text, String background, Theme theme, double ratio, double limit) {
        this.text = text;
        this.background = background;
        this.theme = theme;
        this.ratio = ratio;
        this.passed = ratio >= limit;
    }

    @Override
    public String toString() {
        // Rounding up could show 4.50 for a pair that fails.
        double shown = Math.floor(ratio * 100 + 1e-6) / 100;
        return String.format(
                Locale.ROOT, "%s  %5.2f:1  %s on %s (%s)", passed ? "pass" : "FAIL", shown, text, background, theme.label);
    }
}
