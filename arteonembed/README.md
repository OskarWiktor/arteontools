# arteonembed

A Go package that puts the free tools from [ArteonTools](https://arteontools.com) on your page: unit converters (px to rem, centimeters to pixels, bar to psi and many more), a [color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker), a [word and character counter](https://arteontools.com/text/text-analysis/word-and-character-counter) and other everyday tools. There are more than 300 in English and up to 18 languages. The widgets show no ads and need no account or API key.

The package has no dependencies and makes no network requests. The list of tools is compiled in, so a typo in a tool name returns an error instead of putting an empty frame on your page.

## Installation

```
go get github.com/OskarWiktor/arteontools/arteonembed
```

It needs Go 1.21 or newer.

## In a template

```go
tmpl := template.Must(template.New("page").Funcs(arteonembed.FuncMap()).Parse(`
{{ arteontool "px-to-rem" }}
{{ arteontool "contrast-checker" "lang" "de" "theme" "dark" "color" "#1d4ed8" }}
{{ arteontoolScript }}
`))
```

`arteontoolScript` adds a small script that fits the height of each widget to the tool. Put it on the page once. Without it the frame keeps its starting height and scrolls inside.

## In code

```go
html, err := arteonembed.HTML("px-to-rem", arteonembed.Options{Lang: "fr", Theme: "auto", Border: true})

// The address alone, for your own iframe:
src, err := arteonembed.URL("px-to-rem", arteonembed.Options{})

// All tools in a language, for example for a select field:
for _, tool := range arteonembed.Tools("en") {
	fmt.Println(tool.Slug, tool.Title)
}
```

The tool name is the last part of the widget address on the [widgets page](https://arteontools.com/widgets), for example `contrast-checker`, `cm-to-px-dpi` or `word-counter`.

| Option | Values | Default |
| --- | --- | --- |
| `Lang` | two-letter language code, for example `de` | `en` |
| `Theme` | `light`, `dark`, `auto` (matches the visitor's system) | `light` |
| `Color` | `default`, `blue`, `violet`, `red`, `orange`, `pink`, `graphite` or a hex color | `default` |
| `Corners` | `rounded`, `square` | `rounded` |
| `Text` | `normal`, `large` | `normal` |
| `Border` | a thin line around the widget | off |
| `Height` | starting height in pixels, from 200 to 3000 | 640 |
| `Credit` | a line under the widget with a link to the tool page | off |

An unknown tool, language or value returns `ErrUnknownTool`, `ErrUnknownLang` or `ErrInvalidOption`.

## External service

The tool runs in an iframe loaded from arteontools.com. When a visitor opens a page with the widget, their browser connects to arteontools.com, which receives the visitor's IP address, browser details and the address of your page, as with any embedded content. Everything typed into the tool is processed in the visitor's browser. See the [terms of service](https://arteontools.com/terms-of-service) and the [privacy policy](https://arteontools.com/privacy-policy).

## Links

- [ArteonTools](https://arteontools.com)
- [All widgets](https://arteontools.com/widgets)
- [Hugo module with the same widgets](https://github.com/OskarWiktor/arteontools/tree/main/hugo)

## License

MIT
