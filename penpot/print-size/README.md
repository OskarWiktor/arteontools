# Print Size for Penpot

A [Penpot](https://penpot.app) plugin for work that ends up on paper.

- Creates a board in a real paper size: A6 to A1, Letter, Legal, Tabloid, four business card sizes or your own size in mm, cm or inches.
- You choose the resolution, 300 DPI by default, and a bleed. Guides mark the trim line.
- Shows how large the selected layers print at that resolution, in centimetres and inches, and updates while you resize them.
- Follows Penpot's light and dark theme and the language of your browser, in 18 languages.

## Install

In Penpot open the plugin manager (Ctrl + Alt + P), paste this address and click Install:

```
https://cdn.jsdelivr.net/gh/OskarWiktor/arteontools@main/penpot/print-size/manifest.json
```

## Permissions and privacy

The plugin reads and changes the content of the open file: it needs the size of the selected layers and it adds boards. The panel is a static page on arteontools.com that gets only the width and height of the selection. It sends nothing anywhere.

## Changing the texts

Edit `texts.json` or `panel.template.html` and run `node build.mjs`, which writes `panel.html`.

Tested on Penpot 2.20. Made by [ArteonTools](https://arteontools.com). Licence: MIT.
