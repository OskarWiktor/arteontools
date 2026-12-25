# ArteonTools for D

Put free tools from [ArteonTools](https://arteontools.com) on your website: unit converters, a px to rem calculator, a colour contrast checker, a word and character counter and more than 300 others, in up to 18 languages. The library builds the HTML, and the tool itself runs in the visitor's browser.

The list of tools is compiled into your program, so a typo in a tool name throws an exception and never leaves an empty frame on your page. The library makes no network requests and needs only the standard library.

```d
import arteontools;
import std.stdio;

void main()
{
    WidgetOptions options = {lang: "de", theme: "dark"};
    writeln(html("px-to-rem", options));
    writeln(script);
}
```

`script` returns an optional script tag that fits the height of every widget. Add it once per page.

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

`url` returns only the address, `tools` lists the tools of a language, `find` returns one tool and `langs` lists the language codes. All the widgets are on the [widgets page](https://arteontools.com/widgets).

The file `dub.json` is in the root of this repository. Run the tests there with `dub test`.

Licence: MIT
