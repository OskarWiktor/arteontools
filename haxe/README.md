# ArteonTools for Haxe

Put free tools from [ArteonTools](https://arteontools.com) on your website: unit converters, a px to rem calculator, a colour contrast checker, a word and character counter and more than 300 others, in up to 18 languages. The library builds the HTML, and the tool itself runs in the visitor's browser.

The list of tools is compiled into your program, so a typo in a tool name throws an exception and never leaves an empty frame on your page. The library makes no network requests and has no dependencies.

```
haxelib install arteontools
```

```haxe
import arteontools.ArteonTools;

class Main {
	static function main() {
		trace(ArteonTools.html("px-to-rem", {lang: "de", theme: "dark"}));
		trace(ArteonTools.script());
	}
}
```

`script()` returns an optional script tag that fits the height of every widget. Add it once per page.

## Options

| Name | Values | Default |
| --- | --- | --- |
| `lang` | a two-letter code such as `en`, `de`, `pl` or `ja` | `en` |
| `theme` | `light`, `dark`, `auto` | `light` |
| `color` | `default`, `blue`, `violet`, `red`, `orange`, `pink`, `graphite` or a hex code | `default` |
| `corners` | `rounded`, `square` | `rounded` |
| `text` | `normal`, `large` | `normal` |
| `border` | `true` adds a thin line around the widget | `false` |
| `height` | 200 to 3000 pixels | 640 |
| `credit` | `true` adds a line with a link to the tool page | `false` |

## Other functions

- `ArteonTools.url(slug, options)` returns only the address, for an iframe of your own.
- `ArteonTools.tools(lang)` lists the tools of a language with their titles and pages.
- `ArteonTools.find(lang, slug)` returns one tool or null.
- `ArteonTools.langs()` lists the language codes.

You can see all the widgets and copy their names on the [widgets page](https://arteontools.com/widgets).

## Tested on

Haxe 4.3 with the JavaScript, PHP, Python, Neko and interpreter targets.

## Links

- [ArteonTools](https://arteontools.com)
- [Source code and issues](https://github.com/OskarWiktor/arteontools/tree/main/haxe)

Licence: MIT
