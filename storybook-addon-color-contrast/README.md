# Color contrast for Storybook

This addon adds a panel that shows the contrast of your design system colors next to every story. Switch the theme in the toolbar and the numbers follow, so you see at once which pairs stop being readable in dark mode.

![The Color contrast panel lists text and background colors with their contrast and the result](https://raw.githubusercontent.com/OskarWiktor/arteontools/main/storybook-addon-color-contrast/screenshot.png)

The official accessibility addon tests the elements a story draws. This one checks the color variables themselves, including pairs that no story shows yet.

## Getting started

```sh
npx storybook add storybook-addon-color-contrast
```

List your color pairs in `.storybook/preview`:

```js
export const parameters = {
  colorContrast: {
    pairs: [
      { text: '--text', on: ['--background', '--card'] },
      { text: '--muted', on: '--card' },
      { text: '--heading', on: '--background', largeText: true },
    ],
  },
};
```

Open a story and choose the **Color contrast** tab. A story or a component can have its own `parameters.colorContrast` for the colors it uses.

## Options

| Option | Meaning | Default |
| --- | --- | --- |
| `pairs` | Text colors with their backgrounds, see below | required |
| `level` | `'AA'` or `'AAA'` | `'AA'` |

A pair is an object with these fields:

| Field | Meaning |
| --- | --- |
| `text` | The text color: a custom property such as `'--text'`, or a value such as `'#fff'` |
| `on` | One background or a list of backgrounds |
| `level` | Overrides the level for this pair |
| `largeText` | Set it to `true` for text of 24px and more, or bold text from 18.66px |

AA asks for a contrast of 4.5 to 1, or 3 to 1 for large text. AAA asks for 7 to 1 and 4.5 to 1.

## How colors are read

Your browser works out the colors in the place where the story is drawn. That is why `var()`, `light-dark()`, `color-mix()` and a theme set by a decorator all count. A translucent text color is painted over its background first. A translucent background is listed as not measured, because its contrast depends on what is behind it.

## Compatibility

Tested with Storybook 9 and 11 for React and with Storybook 10 for HTML, all with Vite. The addon does not work with React Native, which has no CSS variables.

The package was made with AI assistance. License: MIT.

## Links

- [Documentation](https://arteontools.com/embed/docs/storybook-addon-color-contrast/index.html)
- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) in the browser, which also suggests a readable shade
- [ArteonTools](https://arteontools.com), free tools for text, images and colors
