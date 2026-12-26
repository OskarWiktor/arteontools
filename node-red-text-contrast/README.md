# Readable text color for Node-RED

A status tile that turns yellow, green or dark red needs a different text color each time. This node takes the background color, picks the text color that is easier to read on it, and measures the contrast according to WCAG 2.

![The settings of the text contrast node in the Node-RED editor](https://arteontools.com/embed/docs/node-red-text-contrast/screenshot.png)

## Install

Open **Manage palette** in the Node-RED menu, choose the **Install** tab and search for `text-contrast`. On the command line, run this in your Node-RED folder, usually `~/.node-red`:

```sh
npm install @arteontools/node-red-text-contrast
```

## Use

Send the background color in `msg.payload`. These forms work:

| Form | Example |
| --- | --- |
| Any CSS color | `#ffcc00`, `ffcc00`, `orange`, `rgb(255, 204, 0)`, `hsl(48 100% 50%)` |
| Object with values from 0 to 255 | `{ "r": 255, "g": 204, "b": 0 }` |
| Array with values from 0 to 255 | `[255, 204, 0]` |

The node keeps your message and adds four properties:

| Property | Meaning | For `#ffcc00` |
| --- | --- | --- |
| `msg.textColor` | The text color to use | `#111111` |
| `msg.background` | The background as a hex value | `#ffcc00` |
| `msg.contrast` | The contrast ratio from 1 to 21, rounded down | `12.48` |
| `msg.readable` | `true` when the contrast reaches the chosen level | `true` |

A template node can then build the tile:

```html
<div style="background: {{background}}; color: {{textColor}}">Boiler room</div>
```

For a complete flow, choose **Import** in the Node-RED menu, then **Examples** and this package.

## Settings

- **Background**: the message property with the background color, `msg.payload` by default.
- **Dark text** and **Light text**: the two colors to choose from. Leave one empty to measure a single text color.
- **Level**: AA asks for a contrast of 4.5 to 1 and AAA for 7 to 1. Text of 24px and more, or bold text from 18.66px, needs 3 to 1 at level AA.

A value that is not a color, or a translucent color, sends no message. A catch node receives the error.

Some lights report brightness separately. The node measures only the color it receives.

## Compatibility

Tested with Node-RED 3, 4 and 5. It needs Node.js 18 or newer.

The package was made with AI assistance. License: MIT.

## Links

- [Documentation](https://arteontools.com/embed/docs/node-red-text-contrast/index.html)
- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) in the browser, which also suggests a readable shade
- [ArteonTools](https://arteontools.com), free tools for text, images and colors
