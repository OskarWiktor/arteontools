package com.arteontools.embed;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Builds embed addresses and HTML for the tools on arteontools.com. Makes no network requests. */
public final class EmbedCode {
    /** The optional script tag that fits the height of every widget. One per page is enough. */
    public static final String SCRIPT = "<script src=\"" + Catalog.ORIGIN + "/embed.js\" defer></script>";

    public static final int DEFAULT_HEIGHT = 640;
    public static final int MIN_HEIGHT = 200;
    public static final int MAX_HEIGHT = 3000;

    private static final Pattern HEX_COLOR = Pattern.compile("#?([0-9a-f]{6})");

    private EmbedCode() {
    }

    /** Returns the address of a widget. */
    public static String url(String slug, WidgetOptions options) {
        return resolve(slug, options).src;
    }

    /** Returns the HTML of a widget. Everything in it is escaped. */
    public static String html(String slug, WidgetOptions options) {
        Widget widget = resolve(slug, options);
        String width = options.border() ? "calc(100% - 2px)" : "100%";
        String border = options.border()
                ? "border:1px solid #c9ccc2;border-radius:" + (widget.square ? 0 : 12) + "px"
                : "border:0";
        String dir = widget.lang.equals("ar") ? "rtl" : "ltr";

        StringBuilder out = new StringBuilder()
                .append("<div class=\"arteon-tools-widget\" lang=\"").append(widget.lang)
                .append("\" dir=\"").append(dir).append("\">")
                .append("<iframe src=\"").append(escape(widget.src))
                .append("\" title=\"").append(escape(widget.tool.title()))
                .append("\" data-arteon-embed loading=\"lazy\" allow=\"clipboard-write\" style=\"display:block;width:")
                .append(width).append(";height:").append(widget.height).append("px;").append(border)
                .append("\"></iframe>");
        if (options.credit()) {
            String[] parts = widget.credit.split(Pattern.quote("{brand}"), -1);
            out.append("<p class=\"arteon-tools-widget-credit\" style=\"margin:8px 0 0;font-size:14px\">")
                    .append(escape(parts[0]))
                    .append("<a href=\"").append(escape(widget.tool.pageUrl())).append("\">ArteonTools</a>")
                    .append(parts.length > 1 ? escape(parts[1]) : "")
                    .append("</p>");
        }
        return out.append("</div>").toString();
    }

    static String cleanWord(String value) {
        return value == null ? "" : value.strip().toLowerCase(Locale.ROOT);
    }

    private static Widget resolve(String slug, WidgetOptions options) {
        String wantedLang = cleanWord(options.lang());
        String lang = wantedLang.isEmpty() ? "en" : wantedLang;
        Catalog.Language language = Catalog.language(lang);
        if (language == null) {
            throw new IllegalArgumentException("Unknown language \"" + lang + "\"");
        }
        Tool tool = language.tools().get(cleanWord(slug));
        if (tool == null) {
            throw new IllegalArgumentException("Unknown tool \"" + slug + "\" in language \"" + lang + "\"");
        }
        int height = options.height() == 0 ? DEFAULT_HEIGHT : options.height();
        if (height < MIN_HEIGHT || height > MAX_HEIGHT) {
            throw new IllegalArgumentException("Height " + height + " is outside " + MIN_HEIGHT + " to " + MAX_HEIGHT);
        }

        String corners = pick("corners", options.corners(), List.of("rounded", "square"));
        List<String> query = new ArrayList<>();
        addParameter(query, "color", pickColor(options.color()));
        addParameter(query, "corners", corners);
        addParameter(query, "text", pick("text", options.text(), List.of("normal", "large")));
        addParameter(query, "theme", pick("theme", options.theme(), List.of("light", "dark", "auto")));

        String address = Catalog.ORIGIN + "/embed/" + lang + "/" + tool.slug();
        String src = query.isEmpty() ? address : address + "?" + String.join("&", query);
        return new Widget(lang, src, language.credit(), tool, height, corners.equals("square"));
    }

    private static void addParameter(List<String> query, String name, String value) {
        if (!value.isEmpty()) {
            query.add(name + "=" + value);
        }
    }

    private static String pickColor(String value) {
        Matcher hex = HEX_COLOR.matcher(cleanWord(value));
        return hex.matches()
                ? hex.group(1)
                : pick("color", value, List.of("default", "blue", "violet", "red", "orange", "pink", "graphite"));
    }

    /** Returns the chosen value, or an empty string for the default, which needs no parameter. */
    private static String pick(String name, String value, List<String> allowed) {
        String word = cleanWord(value);
        if (word.isEmpty() || word.equals(allowed.get(0))) {
            return "";
        }
        if (!allowed.contains(word)) {
            throw new IllegalArgumentException(
                    "Unknown " + name + " \"" + word + "\". Use one of: " + String.join(", ", allowed));
        }
        return word;
    }

    private static String escape(String text) {
        return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    private record Widget(String lang, String src, String credit, Tool tool, int height, boolean square) {
    }
}
