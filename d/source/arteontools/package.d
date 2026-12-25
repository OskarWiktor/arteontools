/**
Builds embed addresses and HTML for the free tools on
$(LINK2 https://arteontools.com, ArteonTools): unit converters, a px to rem
calculator, a colour contrast checker, a word and character counter and more
than 300 others, in up to 18 languages.

The library makes no network requests. The list of tools is compiled in, so a
typo in a tool name throws an $(LREF ArteonToolsException) in your program and
never leaves an empty frame on your page.

License: MIT
*/
module arteontools;

import std.algorithm : canFind, sort;
import std.array : appender, join, replace;
import std.exception : enforce;
import std.format : format;
import std.json : parseJSON;
import std.string : indexOf, strip;
import std.uni : toLower;

/// The address the tools are loaded from.
enum origin = "https://arteontools.com";

/// The optional script that fits the frame height to the tool.
enum scriptUrl = origin ~ "/embed.js";

/// Limits of `WidgetOptions.height` in CSS pixels.
enum defaultHeight = 640;
/// ditto
enum minHeight = 200;
/// ditto
enum maxHeight = 3000;

/// Thrown for an unknown tool, language or option.
class ArteonToolsException : Exception
{
    ///
    this(string message, string file = __FILE__, size_t line = __LINE__) pure nothrow @safe
    {
        super(message, file, line);
    }
}

/// One embeddable tool in one language.
struct Tool
{
    /// Names the tool in the embed address, for example "px-to-rem".
    string slug;
    /// The tool name in the given language.
    string title;
    /// The full page of the tool, with instructions.
    string pageUrl;
}

/// The look of a widget. Every field can be left out.
struct WidgetOptions
{
    /// A two-letter language code. Empty means "en".
    string lang;
    /// "light" (default), "dark" or "auto", which follows the visitor's system.
    string theme;
    /// "default", "blue", "violet", "red", "orange", "pink", "graphite" or a
    /// hex colour such as "#1d4ed8".
    string color;
    /// "rounded" (default) or "square".
    string corners;
    /// "normal" (default) or "large".
    string text;
    /// Adds a thin line around the widget.
    bool border;
    /// The starting height in pixels. Zero means `defaultHeight`.
    int height;
    /// Adds a line under the widget with a link to the tool page.
    bool credit;
}

/// Returns the language codes that have tools, in alphabetical order.
string[] langs()
{
    auto codes = catalog.keys;
    codes.sort();
    return codes;
}

/// Returns the tools available in a language. An unknown language gives an
/// empty array.
const(Tool)[] tools(string lang)
{
    const locale = cleanWord(lang) in catalog;
    return locale is null ? null : locale.tools;
}

/// Finds a tool in a language. The result has an empty slug when there is none.
Tool find(string lang, string slug)
{
    const locale = cleanWord(lang) in catalog;
    if (locale is null)
        return Tool.init;
    const tool = cleanWord(slug) in locale.bySlug;
    return tool is null ? Tool.init : *tool;
}

/// Returns the address of a widget for the src of your own iframe.
string url(string slug, WidgetOptions options = WidgetOptions.init)
{
    return resolve(slug, options).src;
}

/// Returns the HTML of a widget. Everything in it is escaped.
string html(string slug, WidgetOptions options = WidgetOptions.init)
{
    const widget = resolve(slug, options);
    const width = options.border ? "calc(100% - 2px)" : "100%";
    const border = options.border
        ? format!"border:1px solid #c9ccc2;border-radius:%dpx"(widget.square ? 0 : 12)
        : "border:0";

    auto result = appender!string;
    result ~= format!`<div class="arteon-tools-widget" lang="%s" dir="%s">`(
        escape(widget.lang), widget.lang == "ar" ? "rtl" : "ltr");
    result ~= format!(`<iframe src="%s" title="%s" data-arteon-embed loading="lazy" `
        ~ `allow="clipboard-write" style="display:block;width:%s;height:%dpx;%s"></iframe>`)(
        escape(widget.src), escape(widget.tool.title), width, widget.height, border);
    if (options.credit)
    {
        enum brand = "{brand}";
        const at = widget.credit.indexOf(brand);
        const before = at < 0 ? widget.credit : widget.credit[0 .. at];
        const after = at < 0 ? "" : widget.credit[at + brand.length .. $];
        result ~= format!(`<p class="arteon-tools-widget-credit" style="margin:8px 0 0;font-size:14px">`
            ~ `%s<a href="%s">ArteonTools</a>%s</p>`)(
            escape(before), escape(widget.tool.pageUrl), escape(after));
    }
    result ~= "</div>";
    return result[];
}

/// Returns the script tag that fits the height of every widget on the page.
/// Add it once per page.
string script()
{
    return `<script src="` ~ scriptUrl ~ `" defer></script>`;
}

///
unittest
{
    WidgetOptions options = {lang: "de", theme: "dark"};
    assert(url("px-to-rem", options) == "https://arteontools.com/embed/de/px-to-rem?theme=dark");
    assert(html("px-to-rem").canFind(`src="https://arteontools.com/embed/en/px-to-rem"`));
}

private:

struct Locale
{
    string credit;
    Tool[] tools;
    Tool[string] bySlug;
}

struct Widget
{
    string lang;
    string src;
    string credit;
    Tool tool;
    int height;
    bool square;
}

// Each thread keeps its own copy, because module variables are thread-local.
Locale[string] loadedCatalog;

ref Locale[string] catalog()
{
    if (loadedCatalog !is null)
        return loadedCatalog;
    foreach (code, source; parseJSON(import("arteontools-catalog.json"))["locales"].object)
    {
        Locale locale;
        locale.credit = source["credit"].str;
        foreach (row; source["tools"].array)
        {
            const tool = Tool(row[0].str, row[1].str, origin ~ row[2].str);
            locale.tools ~= tool;
            locale.bySlug[tool.slug] = tool;
        }
        loadedCatalog[code] = locale;
    }
    return loadedCatalog;
}

Widget resolve(string slug, WidgetOptions options)
{
    Widget widget;
    widget.lang = cleanWord(options.lang);
    if (widget.lang.length == 0)
        widget.lang = "en";
    auto locale = widget.lang in catalog;
    enforce!ArteonToolsException(locale !is null, format!`Unknown language "%s"`(widget.lang));
    const tool = cleanWord(slug) in locale.bySlug;
    enforce!ArteonToolsException(tool !is null,
        format!`Unknown tool "%s" in language "%s"`(slug, widget.lang));
    widget.tool = *tool;
    widget.credit = locale.credit;

    widget.height = options.height == 0 ? defaultHeight : options.height;
    enforce!ArteonToolsException(widget.height >= minHeight && widget.height <= maxHeight,
        format!"Height %d is outside %d to %d"(widget.height, minHeight, maxHeight));

    const corners = pick("corners", options.corners, ["rounded", "square"]);
    widget.square = corners == "square";
    string[] query;
    void add(string name, string value)
    {
        if (value.length)
            query ~= name ~ "=" ~ value;
    }

    add("color", pickColor(options.color));
    add("corners", corners);
    add("text", pick("text", options.text, ["normal", "large"]));
    add("theme", pick("theme", options.theme, ["light", "dark", "auto"]));

    widget.src = origin ~ "/embed/" ~ widget.lang ~ "/" ~ widget.tool.slug;
    if (query.length)
        widget.src ~= "?" ~ query.join("&");
    return widget;
}

string pickColor(string value)
{
    const word = cleanWord(value);
    const digits = word.length && word[0] == '#' ? word[1 .. $] : word;
    if (digits.length == 6 && isHex(digits))
        return digits;
    return pick("color", word, ["default", "blue", "violet", "red", "orange", "pink", "graphite"]);
}

bool isHex(string digits)
{
    foreach (char c; digits)
        if (!(c >= '0' && c <= '9') && !(c >= 'a' && c <= 'f'))
            return false;
    return true;
}

// Returns the chosen value, or an empty string for the default, which needs
// no parameter in the address.
string pick(string name, string value, string[] allowed)
{
    const word = cleanWord(value);
    if (word.length == 0 || word == allowed[0])
        return "";
    enforce!ArteonToolsException(allowed.canFind(word),
        format!`Unknown %s "%s". Use one of: %s`(name, word, allowed.join(", ")));
    return word;
}

string cleanWord(string value)
{
    return value.strip.toLower;
}

string escape(string text)
{
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        .replace(`"`, "&#34;").replace("'", "&#39;");
}

// Compares the output with test vectors written by the Go package.
unittest
{
    import std.exception : assertThrown;
    import std.file : exists, readText;

    enum vectorsFile = "haxe/test/vectors.json";
    if (vectorsFile.exists)
    {
        size_t checked;
        foreach (v; parseJSON(readText(vectorsFile)).array)
        {
            WidgetOptions options = {
                lang: v["Lang"].str, theme: v["Theme"].str, color: v["Color"].str,
                corners: v["Corners"].str, text: v["Text"].str, border: v["Border"].boolean,
                height: v["Height"].get!int, credit: v["Credit"].boolean
            };
            if (v["Fails"].boolean)
                assertThrown!ArteonToolsException(html(v["Slug"].str, options));
            else
            {
                assert(html(v["Slug"].str, options) == v["HTML"].str, v["HTML"].str);
                assert(url(v["Slug"].str, options) == v["URL"].str);
            }
            checked++;
        }
        assert(checked > 100);
    }

    assert(langs.length == 18);
    assert(tools("en").length > 300);
    assert(tools("xx").length == 0);
    assert(find("pl", " PX-to-rem ").slug == "px-to-rem");
    assert(find("pl", "nope") == Tool.init);
    assert(script == `<script src="https://arteontools.com/embed.js" defer></script>`);
}
