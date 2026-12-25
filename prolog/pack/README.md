# ArteonTools for SWI-Prolog

Put free tools from [ArteonTools](https://arteontools.com) in web pages made with SWI-Prolog: unit converters, a px to rem calculator, a colour contrast checker, a word and character counter and more than 300 others, in up to 18 languages. The library builds the HTML, and the tool itself runs in the visitor's browser.

The list of tools comes with the pack, so a typo in a tool name raises an error and never leaves an empty frame on your page. The library makes no network requests.

```prolog
?- pack_install(arteontools).
?- use_module(library(arteontools)).
?- arteontools_html('px-to-rem', [lang(de), theme(dark)], HTML).
```

With `library(http/html_write)`:

```prolog
page -->
    html([ h1('Converter'),
           \arteontools_widget('px-to-rem', [color('#1d4ed8')]),
           \arteontools_script
         ]).
```

`arteontools_script//0` adds an optional script that fits the height of every widget. Use it once per page.

| Option | Values | Default |
| --- | --- | --- |
| `lang(Lang)` | a two-letter code such as `en`, `de`, `pl` or `ja` | `en` |
| `theme(Theme)` | `light`, `dark`, `auto` | `light` |
| `color(Color)` | `default`, `blue`, `violet`, `red`, `orange`, `pink`, `graphite` or a hex code | `default` |
| `corners(Corners)` | `rounded`, `square` | `rounded` |
| `text(Size)` | `normal`, `large` | `normal` |
| `border(Boolean)` | adds a thin line around the widget | `false` |
| `height(Pixels)` | 200 to 3000 | 640 |
| `credit(Boolean)` | adds a line with a link to the tool page | `false` |

`arteontools_url/3` gives only the address, and `arteontools_tool/4` lists the tools of a language with their titles and pages. All the widgets are on the [widgets page](https://arteontools.com/widgets).

Licence: MIT
