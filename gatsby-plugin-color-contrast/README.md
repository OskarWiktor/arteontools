# Color contrast check for Gatsby

This plugin keeps the text on your Gatsby site readable. Before the site is built, it measures the contrast of the colors in your CSS custom properties, in the light and the dark theme, and compares it with WCAG 2.

## Getting started

```sh
npm install gatsby-plugin-color-contrast
```

```js
// gatsby-config.js
module.exports = {
  plugins: [
    {
      resolve: 'gatsby-plugin-color-contrast',
      options: {
        css: 'src/styles/global.css',
        themes: { dark: '.dark' },
        pairs: [
          { text: '--text', on: ['--background', '--card'] },
          { text: '--link', on: '--background' },
        ],
      },
    },
  ],
};
```

`gatsby build` stops when a pair is too hard to read and lists it with its contrast. `gatsby develop` only shows a warning when it starts, so a color you are still choosing does not stop your work.

## Options

| Option | Meaning | Default |
| --- | --- | --- |
| `css` | One CSS file or a list of files with your color variables | required |
| `pairs` | Text colors with their backgrounds, see below | required |
| `themes` | Selectors that switch a theme on, such as `{ dark: '.dark' }` | |
| `level` | `'AA'` or `'AAA'` | `'AA'` |
| `failBuild` | Stop `gatsby build` when a pair is below the limit | `true` |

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

Tested with Gatsby 5.16. It needs Node.js 20 or newer.

The package was made with AI assistance. License: MIT.

## Links

- [Documentation](https://arteontools.com/embed/docs/gatsby-plugin-color-contrast/index.html)
- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) in the browser, which also suggests a readable shade
- [ArteonTools](https://arteontools.com), free tools for text, images and colors
