package com.arteontools.colorcontrast;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import org.gradle.api.GradleException;

/** Measures pairs of colors and compares them with a limit. */
final class ContrastCheck {
    private final AndroidColors colors;
    private final double limit;

    ContrastCheck(AndroidColors colors, double limit) {
        this.colors = colors;
        this.limit = limit;
    }

    static double limit(String level, boolean largeText) {
        switch (level.trim().toUpperCase(Locale.ROOT)) {
            case "AA":
                return largeText ? 3.0 : 4.5;
            case "AAA":
                return largeText ? 4.5 : 7.0;
            default:
                throw new GradleException("The level \"" + level + "\" is not known. Use \"AA\" or \"AAA\".");
        }
    }

    List<PairResult> measure(Map<String, List<String>> pairs) {
        List<PairResult> results = new ArrayList<>();
        pairs.forEach((text, backgrounds) -> backgrounds.forEach(background -> {
            results.add(measure(text, background, Theme.LIGHT));
            if (colors.hasDarkValue(text) || colors.hasDarkValue(background)) {
                results.add(measure(text, background, Theme.DARK));
            }
        }));
        return results;
    }

    private PairResult measure(String text, String background, Theme theme) {
        ContrastColor front = find(text, theme);
        ContrastColor back = find(background, theme);
        if (!back.isOpaque()) {
            throw new GradleException("The background \"" + background
                    + "\" is translucent, so its contrast depends on what is behind it. Use the opaque color that people see.");
        }
        return new PairResult(text, background, theme, front.contrastWith(back), limit);
    }

    private ContrastColor find(String name, Theme theme) {
        if (!colors.contains(name)) {
            return ContrastColor.fromHex(name).orElseThrow(() -> new GradleException("There is no color named \"" + name
                    + "\". Use a name from values/colors.xml or a value such as #1A73E8."));
        }
        Optional<ContrastColor> color = colors.find(name, theme);
        return color.orElseThrow(() -> new GradleException(
                "The color \"" + name + "\" has no value that can be measured in the " + theme.label + " theme."));
    }
}
