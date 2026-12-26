package com.arteontools.colorcontrast;

import java.util.Optional;
import java.util.regex.Pattern;

/** An sRGB color with channels and alpha from 0 to 1. */
final class ContrastColor {
    private static final Pattern HEX = Pattern.compile("#[0-9a-fA-F]+");

    private final double red;
    private final double green;
    private final double blue;
    private final double alpha;

    private ContrastColor(double red, double green, double blue, double alpha) {
        this.red = red;
        this.green = green;
        this.blue = blue;
        this.alpha = alpha;
    }

    /** Reads #RGB and #RRGGBB. */
    static Optional<ContrastColor> fromHex(String text) {
        return parse(text, false);
    }

    /** Reads #RGB, #RRGGBB and the Android forms with alpha first: #ARGB and #AARRGGBB. */
    static Optional<ContrastColor> fromAndroidHex(String text) {
        return parse(text, true);
    }

    private static Optional<ContrastColor> parse(String text, boolean alphaAllowed) {
        String value = text.trim();
        if (!HEX.matcher(value).matches()) {
            return Optional.empty();
        }
        String digits = value.substring(1);
        if (digits.length() == 3 || digits.length() == 4) {
            digits = digits.replaceAll("(.)", "$1$1");
        }
        boolean hasAlpha = digits.length() == 8;
        if (digits.length() != 6 && !(hasAlpha && alphaAllowed)) {
            return Optional.empty();
        }
        int start = hasAlpha ? 2 : 0;
        return Optional.of(new ContrastColor(
                channel(digits, start),
                channel(digits, start + 2),
                channel(digits, start + 4),
                hasAlpha ? channel(digits, 0) : 1.0));
    }

    private static double channel(String digits, int start) {
        return Integer.parseInt(digits.substring(start, start + 2), 16) / 255.0;
    }

    boolean isOpaque() {
        return alpha >= 1.0;
    }

    double contrastWith(ContrastColor background) {
        double first = over(background).luminance();
        double second = background.luminance();
        return (Math.max(first, second) + 0.05) / (Math.min(first, second) + 0.05);
    }

    /** Draws a translucent color over an opaque one, the way the screen does. */
    private ContrastColor over(ContrastColor background) {
        return new ContrastColor(
                mix(red, background.red),
                mix(green, background.green),
                mix(blue, background.blue),
                1.0);
    }

    private double mix(double front, double back) {
        return front * alpha + back * (1 - alpha);
    }

    private double luminance() {
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue);
    }

    private static double linear(double channel) {
        return channel <= 0.04045 ? channel / 12.92 : Math.pow((channel + 0.055) / 1.055, 2.4);
    }
}
