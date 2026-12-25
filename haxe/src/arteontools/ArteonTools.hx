package arteontools;

import haxe.Json;
import haxe.Resource;

/** One embeddable tool in one language. **/
typedef Tool = {
	/** Names the tool in the embed address, for example "px-to-rem". **/
	var slug:String;

	/** The tool name in the given language. **/
	var title:String;

	/** The full page of the tool, with instructions. **/
	var pageUrl:String;
}

/** The look of a widget. Every field can be left out. **/
typedef WidgetOptions = {
	/** A two-letter language code. The default is "en". **/
	@:optional var lang:String;

	/** "light" (default), "dark" or "auto", which follows the visitor's system. **/
	@:optional var theme:String;

	/** "default", "blue", "violet", "red", "orange", "pink", "graphite" or a hex colour such as "#1d4ed8". **/
	@:optional var color:String;

	/** "rounded" (default) or "square". **/
	@:optional var corners:String;

	/** "normal" (default) or "large". **/
	@:optional var text:String;

	/** Adds a thin line around the widget. **/
	@:optional var border:Bool;

	/** The starting height in pixels, from 200 to 3000. The default is 640. **/
	@:optional var height:Int;

	/** Adds a line under the widget with a link to the tool page. **/
	@:optional var credit:Bool;
}

private typedef Locale = {
	var credit:String;
	var tools:Array<Tool>;
	var bySlug:Map<String, Tool>;
}

private typedef Widget = {
	var lang:String;
	var src:String;
	var credit:String;
	var tool:Tool;
	var height:Int;
	var square:Bool;
}

/**
	Builds embed addresses and HTML for the free tools on https://arteontools.com.

	The library makes no network requests. The list of tools is compiled in, so
	a typo in a tool name throws an `ArteonToolsException` in your program.
**/
class ArteonTools {
	/** The address the tools are loaded from. **/
	public static inline final ORIGIN = "https://arteontools.com";

	/** The optional script that fits the frame height to the tool. **/
	public static inline final SCRIPT_URL = "https://arteontools.com/embed.js";

	public static inline final DEFAULT_HEIGHT = 640;
	public static inline final MIN_HEIGHT = 200;
	public static inline final MAX_HEIGHT = 3000;

	static var catalog:Null<Map<String, Locale>>;

	/** Returns the language codes that have tools, in alphabetical order. **/
	public static function langs():Array<String> {
		final codes = [for (code in loadCatalog().keys()) code];
		codes.sort(Reflect.compare);
		return codes;
	}

	/** Returns the tools available in a language. An unknown language gives an empty array. **/
	public static function tools(lang:String):Array<Tool> {
		final locale = loadCatalog().get(cleanWord(lang));
		return locale == null ? [] : locale.tools.copy();
	}

	/** Finds a tool in a language, or returns null. **/
	public static function find(lang:String, slug:String):Null<Tool> {
		final locale = loadCatalog().get(cleanWord(lang));
		return locale == null ? null : locale.bySlug.get(cleanWord(slug));
	}

	/** Returns the address of a widget for the src of your own iframe. **/
	public static function url(slug:String, ?options:WidgetOptions):String {
		return resolve(slug, options).src;
	}

	/** Returns the HTML of a widget. Everything in it is escaped. **/
	public static function html(slug:String, ?options:WidgetOptions):String {
		final widget = resolve(slug, options);
		final hasBorder = options != null && options.border == true;
		final hasCredit = options != null && options.credit == true;
		final width = hasBorder ? "calc(100% - 2px)" : "100%";
		final border = hasBorder ? 'border:1px solid #c9ccc2;border-radius:${widget.square ? 0 : 12}px' : "border:0";
		final dir = widget.lang == "ar" ? "rtl" : "ltr";

		var out = '<div class="arteon-tools-widget" lang="${escape(widget.lang)}" dir="$dir">';
		out += '<iframe src="${escape(widget.src)}" title="${escape(widget.tool.title)}" data-arteon-embed loading="lazy" allow="clipboard-write" style="display:block;width:$width;height:${widget.height}px;$border"></iframe>';
		if (hasCredit) {
			final parts = widget.credit.split("{brand}");
			final after = parts.length > 1 ? parts[1] : "";
			out += '<p class="arteon-tools-widget-credit" style="margin:8px 0 0;font-size:14px">${escape(parts[0])}<a href="${escape(widget.tool.pageUrl)}">ArteonTools</a>${escape(after)}</p>';
		}
		return out + "</div>";
	}

	/** Returns the script tag that fits the height of every widget. Add it once per page. **/
	public static function script():String {
		return '<script src="$SCRIPT_URL" defer></script>';
	}

	static function loadCatalog():Map<String, Locale> {
		if (catalog != null)
			return catalog;
		final raw = Json.parse(Resource.getString(CatalogResource.NAME));
		final loaded = new Map<String, Locale>();
		for (code in Reflect.fields(raw.locales)) {
			final source = Reflect.field(raw.locales, code);
			final rows:Array<Array<String>> = source.tools;
			final tools = [for (row in rows) {slug: row[0], title: row[1], pageUrl: ORIGIN + row[2]}];
			loaded.set(code, {
				credit: source.credit,
				tools: tools,
				bySlug: [for (tool in tools) tool.slug => tool]
			});
		}
		return catalog = loaded;
	}

	static function resolve(slug:String, options:Null<WidgetOptions>):Widget {
		final chosen:WidgetOptions = options == null ? {} : options;
		final wantedLang = cleanWord(chosen.lang);
		final lang = wantedLang == "" ? "en" : wantedLang;
		final locale = loadCatalog().get(lang);
		if (locale == null)
			throw new ArteonToolsException('Unknown language "$lang"');
		final tool = locale.bySlug.get(cleanWord(slug));
		if (tool == null)
			throw new ArteonToolsException('Unknown tool "$slug" in language "$lang"');

		final height = chosen.height == null || chosen.height == 0 ? DEFAULT_HEIGHT : chosen.height;
		if (height < MIN_HEIGHT || height > MAX_HEIGHT)
			throw new ArteonToolsException('Height $height is outside $MIN_HEIGHT to $MAX_HEIGHT');

		final corners = pick("corners", chosen.corners, ["rounded", "square"]);
		final query = [
			for (pair in [
				{name: "color", value: pickColor(chosen.color)},
				{name: "corners", value: corners},
				{name: "text", value: pick("text", chosen.text, ["normal", "large"])},
				{name: "theme", value: pick("theme", chosen.theme, ["light", "dark", "auto"])}
			])
				if (pair.value != "") '${pair.name}=${pair.value}'
		];
		final address = '$ORIGIN/embed/$lang/${tool.slug}';
		return {
			lang: lang,
			src: query.length == 0 ? address : address + "?" + query.join("&"),
			credit: locale.credit,
			tool: tool,
			height: height,
			square: corners == "square"
		};
	}

	static function pickColor(value:Null<String>):String {
		final word = cleanWord(value);
		final hex = ~/^#?([0-9a-f]{6})$/;
		if (hex.match(word))
			return hex.matched(1);
		return pick("color", word, ["default", "blue", "violet", "red", "orange", "pink", "graphite"]);
	}

	/** Returns the chosen value, or an empty string for the default, which needs no parameter. **/
	static function pick(name:String, value:Null<String>, allowed:Array<String>):String {
		final word = cleanWord(value);
		if (word == "" || word == allowed[0])
			return "";
		if (allowed.indexOf(word) == -1)
			throw new ArteonToolsException('Unknown $name "$word". Use one of: ${allowed.join(", ")}');
		return word;
	}

	static function cleanWord(value:Null<String>):String {
		return value == null ? "" : StringTools.trim(value).toLowerCase();
	}

	static function escape(text:String):String {
		return StringTools.replace(StringTools.htmlEscape(text, true), "&#039;", "&#39;");
	}
}
