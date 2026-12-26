# Color contrast check for Gradle

This plugin checks that people can read the text in your Android app. It takes the colors from your `res` folder, in the light and the dark theme, and measures the contrast of each pair you list according to WCAG 2. The build fails when a pair is too hard to read.

## Getting started

Add the plugin to the `build.gradle.kts` of your app module and list the text colors with the backgrounds they appear on:

```kotlin
plugins {
    id("com.arteontools.color-contrast") version "1.0.0"
}

colorContrast {
    pair("text_primary", "background", "card")
    pair("on_brand", "brand")
    pair("#FFFFFF", "error")
}
```

In a Groovy script:

```groovy
plugins {
    id 'com.arteontools.color-contrast' version '1.0.0'
}

colorContrast {
    pair 'text_primary', 'background', 'card'
    pair 'on_brand', 'brand'
}
```

The text color goes first, then one or more backgrounds. Write the name of a color resource, or a value such as `#1A73E8`.

Run `./gradlew checkColorContrast`. The task is also a part of `./gradlew check`:

```
Color pairs below 4.5:1: 1 of 6
pass  16.09:1  text_primary on background (light)
pass  15.54:1  text_primary on background (dark)
pass  14.46:1  text_primary on card (light)
pass  13.83:1  text_primary on card (dark)
pass   4.50:1  on_brand on brand (light)
FAIL   4.15:1  on_brand on brand (dark)
```

The same list is saved in `build/reports/color-contrast.txt`.

## Options

| Option | Meaning | Default |
| --- | --- | --- |
| `pair(text, backgrounds...)` | A text color with its backgrounds | |
| `level` | `"AA"` or `"AAA"` | `"AA"` |
| `largeText` | Use the lower limit for large text | `false` |
| `failBuild` | Fail the build when a pair is below the limit | `true` |
| `resFolders` | The `res` folders to read, a later one overrides an earlier one | `src/main/res` |

AA asks for a contrast of 4.5 to 1, or 3 to 1 for large text. AAA asks for 7 to 1 and 4.5 to 1.

A product flavor with its own colors:

```kotlin
colorContrast {
    resFolders.from("src/main/res", "src/pro/res")
}
```

## Limits

- The plugin reads color values, not your screens, so you list the pairs that appear together.
- It reads `<color>` items from `values` and `values-night` and follows references such as `@color/brand`. Color state lists, theme attributes such as `?attr/colorPrimary` and colors written in Kotlin code are not read.
- A translucent text color is drawn over its background first. A translucent background stops the check, because its contrast depends on what is behind it.

## Compatibility

Tested with Gradle 7.6, 8.5, 8.14 and 9.9 and with Android Gradle plugin 8.13. It needs Java 11 or newer and supports the configuration cache and the build cache.

The plugin was made with AI assistance. License: MIT.

## Links

- [Documentation](https://arteontools.com/embed/docs/gradle-color-contrast/index.html)
- [Color contrast checker in the browser](https://arteontools.com/colours/palettes-contrast/color-contrast-checker), which also suggests a readable shade
- [All ArteonTools libraries and plugins](https://github.com/OskarWiktor/arteontools)
