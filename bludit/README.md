# ArteonTools for Bludit

Shows a free tool from [arteontools.com](https://arteontools.com/widgets) in a Bludit page: a unit converter, a character counter, a contrast checker and hundreds more in 18 languages.

## Install

1. Download [`arteontools-bludit-1.0.0.zip`](../downloads/arteontools-bludit-1.0.0.zip) and unpack the folder `arteontools` into `bl-plugins/`.
2. Open **Plugins** in the admin panel and activate **ArteonTools**.

## Use

Open the settings of the plugin, choose a tool and copy the code. Paste it into a page:

```
[arteontool px-to-rem]
```

The settings also set the look of all tools. You can change it for one tool in its code:

```
[arteontool px-to-rem lang=de theme=dark color=1a73e8 corners=square text=large border=yes credit=yes height=640]
```

| Option | Values |
| --- | --- |
| `lang` | A language code such as `en`, `de` or `es`. Without it the tool follows the site language, then English. |
| `theme` | `light`, `dark`, `auto` |
| `color` | `default`, `blue`, `violet`, `red`, `orange`, `pink`, `graphite` or a code such as `1a73e8` |
| `corners` | `rounded`, `square` |
| `text` | `normal`, `large` |
| `border` | `yes`, `no` |
| `credit` | `yes` adds one line below the tool with a link to its page. Off by default. |
| `height` | Height in pixels before the tool loads, from 200 to 3000. Then it adjusts by itself. |

A wrong value is skipped and the one from the settings is used. Codes inside `<code>` and `<pre>` stay as text. If the name of the tool is wrong, the page source contains a comment about it.

Tools run in the visitor's browser, in an iframe loaded from arteontools.com. The plugin needs no account or key.

Tested on Bludit 3.22 with PHP 8.3. The settings are in English, German and Spanish.

## License

[MIT](arteontools/LICENSE)
