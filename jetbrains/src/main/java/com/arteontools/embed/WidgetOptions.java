package com.arteontools.embed;

/**
 * The look of a widget. Null and empty text values, and height 0, mean the default.
 *
 * @param lang    a two-letter language code, "en" by default
 * @param theme   "light" (default), "dark" or "auto", which follows the visitor's system
 * @param color   "default", "blue", "violet", "red", "orange", "pink", "graphite" or a hex colour such as "#1d4ed8"
 * @param corners "rounded" (default) or "square"
 * @param text    "normal" (default) or "large"
 * @param border  adds a thin line around the widget
 * @param height  the starting height in pixels, from 200 to 3000, 640 by default
 * @param credit  adds a line under the widget with a link to the tool page
 */
public record WidgetOptions(String lang, String theme, String color, String corners, String text,
                            boolean border, int height, boolean credit) {
    public static WidgetOptions defaults(String lang) {
        return new WidgetOptions(lang, null, null, null, null, false, 0, false);
    }
}
