# jekyll-arteontools

A Jekyll plugin with an `arteontool` tag. It puts one of more than 300 free tools from [ArteonTools](https://arteontools.com) on a page: unit converters (px to rem, centimeters to pixels, bar to psi and many more), a [color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker), a [word and character counter](https://arteontools.com/text/text-analysis/word-and-character-counter) and other everyday tools. The widgets are available in up to 18 languages, show no ads and need no account or API key.

## Installation

Add the plugin to the `Gemfile` of your site:

```ruby
group :jekyll_plugins do
  gem "jekyll-arteontools", git: "https://github.com/OskarWiktor/arteontools", glob: "jekyll/*.gemspec"
end
```

Then run `bundle install`. The plugin was tested on Jekyll 3.10 and 4.4 and needs Ruby 2.7 or newer. The classic GitHub Pages build does not run extra plugins, so on GitHub Pages build the site with GitHub Actions.

## Tag

```liquid
{% arteontool px-to-rem %}

{% arteontool contrast-checker lang:de theme:dark color:"#1d4ed8" border:true %}

{% arteontool {{ page.tool }} %}
```

The tool name is the last part of the widget address on the [widgets page](https://arteontools.com/widgets), for example `contrast-checker`, `cm-to-px-dpi` or `word-counter`.

| Option | Values | Default |
| --- | --- | --- |
| `lang` | two-letter language code, for example `de` | `lang` of the page, then of the site |
| `theme` | `light`, `dark`, `auto` (matches the visitor's system) | `light` |
| `color` | `default`, `blue`, `violet`, `red`, `orange`, `pink`, `graphite` or a hex color in quotes | `default` |
| `corners` | `rounded`, `square` | `rounded` |
| `text` | `normal`, `large` | `normal` |
| `border` | `true` for a thin line around the widget | `false` |
| `height` | starting height in pixels, from 200 to 3000 | `640` |
| `credit` | `true` for a line under the widget with a link to the tool page | `false` |

If the tool is not available in the chosen language, it shows in the page language or in English. An unknown tool name or option stops the build with a message that names the file.

To turn the credit line on for the whole site, add this to `_config.yml`:

```yaml
arteontools:
  credit: true
```

## External service

The tool runs in an iframe loaded from arteontools.com, and a small script from the same address fits the frame height to the tool. When a visitor opens a page with the widget, their browser connects to arteontools.com, which receives the visitor's IP address, browser details and the address of your page, as with any embedded content. Everything typed into the tool is processed in the visitor's browser. See the [terms of service](https://arteontools.com/terms-of-service) and the [privacy policy](https://arteontools.com/privacy-policy).

## License

MIT
