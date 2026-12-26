# p5.contrast

A p5.js library that measures the WCAG contrast between two colors and picks black or white text for any background. It works with p5.js 1.x and 2.x, in global and instance mode, and with every `colorMode()`.

## Installation

Add the script after p5.js:

```html
<script src="https://cdn.jsdelivr.net/npm/p5@1.11.10/lib/p5.min.js"></script>
<script src="https://cdn.jsdelivr.net/gh/OskarWiktor/arteontools@main/p5/p5.contrast.js"></script>
```

## Functions

Each function accepts the same values as `color()`: a p5.Color, a CSS string such as `'#1d4ed8'`, a gray value or an array.

| Function | Result |
| --- | --- |
| `contrastRatio(a, b)` | contrast from 1 to 21, for example `6.70` for white on `#1d4ed8` |
| `contrastLevel(a, b)` | `'AAA'`, `'AA'` or `'fail'` for normal text |
| `contrastLevel(a, b, true)` | the same for large text, which needs less contrast |
| `readableColor(bg)` | black or white, whichever reads better on `bg` |

```js
function draw() {
  const bg = color(mouseX, 120, 200);
  background(bg);
  fill(readableColor(bg));
  text(contrastRatio(readableColor(bg), bg).toFixed(2) + ':1', 20, 40);
}
```

A missing color or text that `color()` cannot read throws a `TypeError` with an explanation.

The [examples/readable-text](examples/readable-text) sketch changes the background with the mouse and keeps the text readable.

## Where the numbers come from

WCAG 2 asks for 4.5:1 in normal text and 3:1 in large text for level AA, and 7:1 and 4.5:1 for AAA. The same formula runs in the [color contrast checker on ArteonTools](https://arteontools.com/colours/palettes-contrast/color-contrast-checker), where you can try colors before you put them in a sketch.

License: MIT
