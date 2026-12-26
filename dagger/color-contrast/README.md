# Color contrast check for Dagger

This module checks that people can read the text on your site. It reads the color variables from your CSS, in the light and the dark theme, and measures the pairs you list according to WCAG 2. `dagger check` fails when a pair is too hard to read.

## Getting started

```sh
dagger install github.com/OskarWiktor/arteontools/dagger/color-contrast
```

Save the colors to check as `color-contrast.json` in the root of your repository:

```json
{
  "css": "src/index.css",
  "themes": { "dark": ".dark" },
  "pairs": [
    { "text": "--foreground", "on": ["--background", "--card"] },
    { "text": "--muted-foreground", "on": "--muted" }
  ]
}
```

Run `dagger check`. To see the result as text without failing, run `dagger api call color-contrast report`:

```
Too hard to read: 1 of 6 color pairs
   4.34:1, needs 4.5:1  --muted-foreground on --muted (light)
```

## Settings file

| Field | Meaning |
| --- | --- |
| `css` | One CSS file or a list of files, relative to the settings file |
| `pairs` | Text colors (`text`) with one or more backgrounds (`on`). Add `"largeText": true` for text of 24px and more |
| `themes` | Selectors that switch a theme on. Dark colors in `prefers-color-scheme` and `light-dark()` are found without it |
| `level` | `"AA"` or `"AAA"`, for all pairs or for one of them |

## Module settings

| Setting | Meaning | Default |
| --- | --- | --- |
| `config` | Path of the settings file | `color-contrast.json` |
| `image` | Image with Node.js 20 or newer | `node:24-alpine` |

```sh
dagger module settings color-contrast config web/color-contrast.json
```

The check sends nothing anywhere. It reads only the settings file and the `.css` files. Sass and Less files have to be compiled first.

Tested with Dagger 1.0.0. The module was made with AI assistance. License: MIT.

## Links

- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) in the browser, which also suggests a readable shade
- [ArteonTools](https://arteontools.com), free tools for text, images and colors
- [Source code of the check](https://github.com/OskarWiktor/arteontools/tree/main/css-token-contrast)
