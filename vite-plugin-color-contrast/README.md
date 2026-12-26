# Color contrast check for Vite

This plugin checks that people can read the text on your site. It takes the colors from your CSS custom properties, in the light and the dark theme, and measures each pair you list according to WCAG 2. The build stops when a pair is too hard to read.

## Getting started

```sh
npm install --save-dev vite-plugin-color-contrast
```

Name the CSS file with your colors and list the text colors with the backgrounds they appear on:

```js
// vite.config.js
import { defineConfig } from 'vite';
import colorContrast from 'vite-plugin-color-contrast';

export default defineConfig({
  plugins: [
    colorContrast({
      css: 'src/index.css',
      themes: { dark: '.dark' },
      pairs: [
        { text: '--foreground', on: ['--background', '--card'] },
        { text: '--muted-foreground', on: '--muted' },
        { text: '#fff', on: '--destructive' },
      ],
    }),
  ],
});
```

`vite build` stops and shows the pairs that need a change:

```
Too hard to read: 2 of 12 color pairs
   4.34:1, needs 4.5:1  --muted-foreground on --muted (light)
   2.88:1, needs 4.5:1  #fff on --destructive (dark)
```

`vite dev` shows the same list as a warning and checks again each time you save the CSS file.

## Options

| Option | Meaning | Default |
| --- | --- | --- |
| `css` | One CSS file or a list of files with your color variables | required |
| `pairs` | Text colors with their backgrounds, see below | required |
| `themes` | Selectors that switch a theme on, such as `{ dark: '.dark' }` | |
| `level` | `'AA'` or `'AAA'` | `'AA'` |
| `failBuild` | Stop the build when a pair is below the limit | `true` |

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

## Compatibility

Tested with Vite 5, 6, 7 and 8 and with Tailwind CSS 4. It needs Node.js 20 or newer.

The package was made with AI assistance. License: MIT.

## Links

- [Documentation](https://arteontools.com/embed/docs/vite-plugin-color-contrast/index.html)
- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) in the browser, which also suggests a readable shade
- [ArteonTools](https://arteontools.com), free tools for text, images and colors
