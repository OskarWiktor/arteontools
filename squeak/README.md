# ColorContrast for Squeak

Adds WCAG 2 contrast methods to the `Color` class in Squeak. Tested in Squeak 6.0.

File in `ColorContrast.st` with the file list, then try it in a workspace:

```smalltalk
Color blue contrastRatioWith: Color white.   "8.59"
Color yellow readableTextColor.              "Color black"
(Color fromString: '#777777') isReadableOn: Color white.             "false"
(Color fromString: '#777777') isReadableAsLargeTextOn: Color white.  "true"
```

| Message | Answer |
| --- | --- |
| `contrastRatioWith:` | Contrast from 1 to 21 |
| `readableTextColor` | Black or white, whichever is easier to read |
| `isReadableOn:` | True when normal text meets level AA (4.5) |
| `isReadableAsLargeTextOn:` | True when large text meets level AA (3) |
| `relativeLuminance` | Luminance from 0 to 1 |

The file also contains the test class `ColorContrastTest`. Run it in the Test Runner.

## Links

- [Color contrast checker in the browser](https://arteontools.com/colours/palettes-contrast/color-contrast-checker)
- [All ArteonTools libraries and plugins](https://github.com/OskarWiktor/arteontools)
