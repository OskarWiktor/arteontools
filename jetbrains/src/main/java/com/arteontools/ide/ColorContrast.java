package com.arteontools.ide;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Contrast of two hex colours according to WCAG 2.2. */
final class ColorContrast {
    private static final Pattern HEX = Pattern.compile("#([0-9a-fA-F]{6}|[0-9a-fA-F]{3})(?![\\w-])");

    private ColorContrast() {
    }

    /** Returns the opaque hex colours in the text as six-digit values with "#", in their order. */
    static List<String> colorsIn(String text) {
        List<String> colors = new ArrayList<>();
        Matcher matcher = HEX.matcher(text);
        while (matcher.find()) {
            String digits = matcher.group(1).toLowerCase(Locale.ROOT);
            colors.add("#" + (digits.length() == 3 ? digits.replaceAll("(.)", "$1$1") : digits));
        }
        return colors;
    }

    static double ratio(String first, String second) {
        double a = luminance(first);
        double b = luminance(second);
        return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
    }

    /** Cuts the ratio to two decimals, so 4.499 never reads as a passing 4.50. */
    static String format(double ratio) {
        return String.format(Locale.ROOT, "%.2f:1", Math.floor(ratio * 100) / 100);
    }

    private static double luminance(String color) {
        int rgb = Integer.parseInt(color.substring(1), 16);
        return 0.2126 * linear(rgb >> 16 & 255) + 0.7152 * linear(rgb >> 8 & 255) + 0.0722 * linear(rgb & 255);
    }

    private static double linear(int channel) {
        double value = channel / 255.0;
        return value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
    }
}
