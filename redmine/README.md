# ArteonTools for Redmine

A wiki macro that shows a free tool from [arteontools.com](https://arteontools.com/widgets) in wiki pages, issues and comments: unit converters, a px to rem calculator, a color contrast checker, a character counter and hundreds more in 18 languages. It is handy when a team keeps design or technical documentation in Redmine and needs the same conversions again and again.

## Install

1. Download [`redmine_arteontools-1.0.0.zip`](../downloads/redmine_arteontools-1.0.0.zip) and unpack the folder `redmine_arteontools` into `plugins/`.
2. Restart Redmine. There are no migrations and no extra gems.

## Use

```
{{arteontool(px-to-rem)}}
{{arteontool(contrast-checker, lang=de, theme=dark, color=1a73e8, border=true)}}
```

The name of a tool is the last part of its widget address, which you find on [arteontools.com/widgets](https://arteontools.com/widgets).

| Option | Values | Default |
| --- | --- | --- |
| `lang` | a language code such as `en`, `de` or `ja` | language of the user, then English |
| `theme` | `light`, `dark`, `auto` | `light` |
| `color` | `default`, `blue`, `violet`, `red`, `orange`, `pink`, `graphite` or a code such as `1a73e8` | `default` |
| `corners` | `rounded`, `square` | `rounded` |
| `text` | `normal`, `large` | `normal` |
| `border` | `true`, `false` | `false` |
| `credit` | `true` adds one line below the tool with a link to its page | `false` |
| `height` | height in pixels before the tool loads, from 200 to 3000 | `640` |

A wrong name or value shows a message with the allowed values in place of the tool.

The tool runs in the visitor's browser, in an iframe loaded from arteontools.com. If your Redmine sits behind a Content-Security-Policy header, allow `https://arteontools.com` in `frame-src` and `script-src`.

Tested on Redmine 6.0.13 and 7.0.4 with Textile and CommonMark formatting.

## License

[MIT](redmine_arteontools/LICENSE)
