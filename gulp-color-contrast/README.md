# Color contrast check for gulp

This plugin measures the contrast of the colors in your stylesheets according to WCAG 2, in the light and the dark theme. The task fails when a text color is too hard to read on its background.

## Getting started

```sh
npm install --save-dev gulp-color-contrast
```

```js
// gulpfile.js
import gulp from 'gulp';
import colorContrast from 'gulp-color-contrast';
import { pipeline } from 'node:stream/promises';

export const css = () =>
  pipeline(
    gulp.src('src/*.css'),
    colorContrast({
      pairs: [
        { text: '--text', on: ['--background', '--card'] },
        { text: '--link', on: '--background' },
      ],
    }),
    gulp.dest('dist'),
  );
```

The files pass through unchanged. All files from `gulp.src()` are checked together, so one of them may define the colors and another one the dark theme. With Sass or Less, put the plugin after the compiler.

Use `pipeline` as above. With `.pipe()` in gulp 5 the task also fails, but gulp adds a message about async completion that has nothing to do with your colors.

## Options

| Option | Meaning | Default |
| --- | --- | --- |
| `pairs` | Text colors with their backgrounds, see below | required |
| `themes` | Selectors that switch a theme on, such as `{ dark: '.dark' }` | |
| `level` | `'AA'` or `'AAA'` | `'AA'` |
| `failBuild` | Stop the task when a pair is below the limit | `true` |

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

Tested with gulp 4 and 5. It needs Node.js 20 or newer.

The package was made with AI assistance. License: MIT.

## Links

- [Documentation](https://arteontools.com/embed/docs/gulp-color-contrast/index.html)
- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) in the browser, which also suggests a readable shade
- [ArteonTools](https://arteontools.com), free tools for text, images and colors
