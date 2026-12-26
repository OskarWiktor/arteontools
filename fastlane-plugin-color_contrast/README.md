# color_contrast plugin for fastlane

`check_color_contrast` checks that people can read the text in your iOS or Android app. It takes the colors straight from your project, in light and dark mode, and measures the contrast of each pair you list according to WCAG 2. The lane stops when a pair is too hard to read.

## Getting started

```bash
fastlane add_plugin color_contrast
```

## iOS and macOS

```ruby
lane :colors do
  check_color_contrast(
    asset_catalog: "App/Assets.xcassets",
    pairs: {
      "TextPrimary" => ["Background", "Card"],
      "#FFFFFF" => "Accent"
    }
  )
end
```

The text color goes first, then the background or an array of backgrounds. Write the name of a color set, or a value such as `#1A73E8`.

## Android

```ruby
lane :colors do
  check_color_contrast(
    android_res: "app/src/main/res",
    pairs: { "text_primary" => "background" }
  )
end
```

The action reads `<color>` items from `values` and `values-night` and follows references such as `@color/brand`.

## Options

| Option | Meaning | Default |
| --- | --- | --- |
| `pairs` | Text colors with their backgrounds | required |
| `asset_catalog` | Path to the `.xcassets` folder | |
| `android_res` | Path to the `res` folder | |
| `level` | `AA` or `AAA` | `AA` |
| `large_text` | Use the lower limit for large text | `false` |
| `fail_lane` | Stop the lane when a pair is below the limit | `true` |

AA asks for a contrast of 4.5 to 1, or 3 to 1 for large text. AAA asks for 7 to 1 and 4.5 to 1.

The action returns the checked pairs with `:text`, `:background`, `:mode`, `:ratio` and `:passed`. The same list is in `lane_context[SharedValues::COLOR_CONTRAST_RESULTS]`.

## Limits

- The action reads color values, not your screens, so you list the pairs that appear together.
- A translucent text color is drawn over its background first. A translucent background stops the action, because its contrast depends on what is behind it.
- Color sets for one device type, high contrast variants and system colors are not read. The same goes for Material theme attributes such as `?attr/colorPrimary`.

## Links

- [Color contrast checker in the browser](https://arteontools.com/colours/palettes-contrast/color-contrast-checker), which also suggests a readable shade
- [All ArteonTools libraries and plugins](https://github.com/OskarWiktor/arteontools)
