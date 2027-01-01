# Palette Check for Sandstorm

Palette Check is an app for [Sandstorm](https://sandstorm.org). Each grain keeps one color palette and shows the contrast ratio of every pair of its colors, rated against WCAG 2.2. Editors can change the palette, and viewers can only look at it.

## Build

You need Go and the `spk` tool, which comes with Sandstorm.

```sh
./build.sh pack palette-check.spk
```

To change the app under your own name, create a new app ID with `spk keygen` and put it in `sandstorm-pkgdef.capnp`.

## Test

```sh
go test .
node --test test/core.test.cjs
```

You can also run the server without Sandstorm. It listens on port 8000 and treats every visitor as a viewer, because Sandstorm is the one that grants the right to edit.

```sh
PALETTE_FILE=palette.json go run .
```

A contrast checker that needs no installation is at [arteontools.com](https://arteontools.com/colours/palettes-contrast/color-contrast-checker).

Claude, an AI assistant, helped write this code. The app was tested on Sandstorm 0.308. The license is MIT.
