# Contrast of CSS color variables

This library measures the WCAG 2 contrast of color pairs in CSS custom properties, in every theme of a stylesheet. It is the part shared by the [Vite](https://www.npmjs.com/package/vite-plugin-color-contrast), [gulp](https://www.npmjs.com/package/gulp-color-contrast) and [Gatsby](https://www.npmjs.com/package/gatsby-plugin-color-contrast) plugins. Use it directly in your own tests and scripts, or run it as a command.

## Getting started

```sh
npm install --save-dev css-token-contrast
```

```js
import { checkFiles, formatFailures } from 'css-token-contrast';

const results = await checkFiles(['src/index.css'], {
  themes: { dark: '.dark' },
  pairs: [{ text: '--text', on: ['--background', '--card'] }],
});

if (results.some((result) => !result.passes)) console.log(formatFailures(results));
```

Each result has the fields `theme`, `text`, `background`, `ratio`, `limit` and `passes`.

## On the command line

Save the settings as `color-contrast.json`:

```json
{
  "css": "src/index.css",
  "themes": { "dark": ".dark" },
  "pairs": [{ "text": "--text", "on": ["--background", "--card"] }]
}
```

Then run `npx css-token-contrast`. It ends with code 1 when a pair is too hard to read, and with code 2 when the settings are wrong. Name another file with `npx css-token-contrast path/to/file.json`. The paths in it are relative to the file itself.

## Functions

| Function | What it does |
| --- | --- |
| `checkFiles(files, options)` | Reads CSS files and measures the pairs in them |
| `checkPairs(sources, options)` | Does the same for CSS you already have, as a list of `{ css, file }` |
| `formatFailures(results)` | Returns a list of the pairs below the limit |
| `formatSuccess(results)` | Returns one line with the number of checked pairs |

## Options

| Option | Meaning | Default |
| --- | --- | --- |
| `pairs` | Text colors with their backgrounds, see below | required |
| `themes` | Selectors that switch a theme on, such as `{ dark: '.dark' }` | |
| `level` | `'AA'` or `'AAA'` | `'AA'` |

A pair is an object with these fields:

| Field | Meaning |
| --- | --- |
| `text` | The text color: a custom property such as `'--text'`, or a value such as `'#fff'` |
| `on` | One background or a list of backgrounds |
| `level` | Overrides the level for this pair |
| `largeText` | Set it to `true` for text of 24px and more, or bold text from 18.66px |

AA asks for a contrast of 4.5 to 1, or 3 to 1 for large text. AAA asks for 7 to 1 and 4.5 to 1.

## Themes

The colors in `:root` and in the Tailwind CSS `@theme` block make the light theme. A dark theme inside `@media (prefers-color-scheme: dark)` and colors written with `light-dark()` are found without any setting. If a class or an attribute switches your theme, name it:

```js
themes: { dark: '.dark', sepia: '[data-theme="sepia"]' }
```

A theme inherits the colors it does not change.

## Limits

- The check reads your color variables, not your pages, so you list the pairs that appear together.
- It reads hex, `rgb()`, `hsl()`, `hwb()`, `lab()`, `oklch()` and `color()` values and follows `var()`. Values that need a browser, such as `color-mix()` and relative colors, stop the check with a message.
- A translucent text color is drawn over its background first. A translucent background also stops the check, because its contrast depends on what is behind it.
- Variables set inside components or in other media queries are left out.

It needs Node.js 20 or newer. The package was made with AI assistance. License: MIT.

## Links

- [Documentation](https://arteontools.com/embed/docs/css-token-contrast/index.html)
- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) in the browser, which also suggests a readable shade
- [ArteonTools](https://arteontools.com), free tools for text, images and colors
