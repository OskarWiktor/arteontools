# Color contrast for Sanity Studio

This plugin adds a field for a text color and a background color. Editors pick both colors in one place, see a sample of the text and learn at once whether people can read it. A pair that fails cannot be published.

![Two color fields, a sample sentence, the result "Fails AA" with the contrast 2.46:1 and a button that offers a readable shade](https://raw.githubusercontent.com/OskarWiktor/arteontools/main/sanity-plugin-color-contrast/screenshot.png)

When a pair fails, a button offers the closest darker or lighter shade of the text color that passes.

## Getting started

```sh
npm install sanity-plugin-color-contrast
```

Add the plugin in `sanity.config.ts`:

```ts
import { defineConfig } from 'sanity';
import { colorContrast } from 'sanity-plugin-color-contrast';

export default defineConfig({
  // ...
  plugins: [colorContrast()],
});
```

Use the `colorPair` type in a schema:

```ts
defineField({ name: 'colors', title: 'Banner colors', type: 'colorPair' });
```

The value is stored as two hex codes, ready for your website:

```json
{ "_type": "colorPair", "text": "#627a86", "background": "#ffffff" }
```

## Options

```ts
defineField({ name: 'smallPrint', type: 'colorPair', options: { level: 'AAA' } });
```

| Option | Meaning | Default |
| --- | --- | --- |
| `level` | `'AA'` or `'AAA'` | `'AA'` |
| `largeText` | Set it to `true` for text of 24px and more, or bold text from 18.66px | `false` |

AA asks for a contrast of 4.5 to 1, or 3 to 1 for large text. AAA asks for 7 to 1 and 4.5 to 1.

## Colors you already have

If your schema already has two color fields, keep them and add a rule. It reads hex strings and values from `@sanity/color-input`.

```ts
import { readableOn } from 'sanity-plugin-color-contrast';

defineField({
  name: 'text',
  type: 'color',
  validation: (rule) => rule.custom(readableOn('background')).warning(),
});
```

`'background'` is the name of the neighboring field. The second argument takes the options from the table above. Without `.warning()` the rule blocks publishing.

## Limits

The plugin reads hex colors without transparency. It ignores the transparency of a color from `@sanity/color-input`, and it cannot judge text on a photo or a gradient.

## Compatibility

Tested with Sanity Studio 6.28 and 7.1, on a wide screen and on a phone-sized one. The package was made with AI assistance. License: MIT.

## Links

- [Documentation](https://arteontools.com/embed/docs/sanity-plugin-color-contrast/index.html)
- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) in the browser
- [ArteonTools](https://arteontools.com), free tools for text, images and colors
