# ArteonTools widgets for Hugo

A Hugo module with an `arteontool` shortcode. It puts one of more than 300 free tools from [ArteonTools](https://arteontools.com) in your content: unit converters (px to rem, centimeters to pixels, bar to psi and many more), a [color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker), a [word and character counter](https://arteontools.com/text/text-analysis/word-and-character-counter) and other everyday tools. The widgets are available in up to 18 languages, show no ads and need no account or API key.

## Installation

Your site has to be a Hugo module. If it isn't yet, run `hugo mod init example.com/my-site` in its folder. Then add this to `hugo.toml`:

```toml
[[module.imports]]
path = "github.com/OskarWiktor/arteontools/hugo"
```

The next `hugo` or `hugo server` command downloads the module. You need Go installed and Hugo 0.120 or newer. The module was tested on Hugo 0.120.4, 0.147.9 and 0.173.1.

## Shortcode

```
{{< arteontool px-to-rem >}}

{{< arteontool tool="contrast-checker" theme="dark" color="#1d4ed8" border=true >}}
```

The tool name is the last part of the widget address on the [widgets page](https://arteontools.com/widgets), for example `contrast-checker`, `cm-to-px-dpi` or `word-counter`.

| Option | Values | Default |
| --- | --- | --- |
| `tool` | name of the tool | required |
| `lang` | two-letter language code, for example `de` | the page language |
| `theme` | `light`, `dark`, `auto` (matches the visitor's system) | `light` |
| `color` | `default`, `blue`, `violet`, `red`, `orange`, `pink`, `graphite` or a hex color | `default` |
| `corners` | `rounded`, `square` | `rounded` |
| `text` | `normal`, `large` | `normal` |
| `border` | `true` for a thin line around the widget | `false` |
| `height` | starting height in pixels, from 200 to 3000 | `640` |
| `credit` | `true` for a line under the widget with a link to the tool page | `false` |

If the tool is not available in the chosen language, it shows in the page language or in English. An unknown tool name or option stops the build with a message that points to the line in your content.

To turn the credit line on for the whole site:

```toml
[params.arteontools]
credit = true
```

## External service

The tool runs in an iframe loaded from arteontools.com, and a small script from the same address fits the frame height to the tool. When a visitor opens a page with the widget, their browser connects to arteontools.com, which receives the visitor's IP address, browser details and the address of your page, as with any embedded content. Everything typed into the tool is processed in the visitor's browser. See the [terms of service](https://arteontools.com/terms-of-service) and the [privacy policy](https://arteontools.com/privacy-policy).

## Links

- [ArteonTools](https://arteontools.com)
- [All widgets](https://arteontools.com/widgets)
- [Go package with the same widgets](https://github.com/OskarWiktor/arteontools/tree/main/arteonembed)

## License

MIT
