# Contrast Check for Lottie Creator

A plugin for [Lottie Creator](https://creator.lottiefiles.com/) that lists the text, fills and strokes of a scene that are hard to see on the background. When a color is animated, the plugin checks it over time and shows the frame with the lowest contrast.

## What it does

- Compares every solid color and gradient stop with one background: the scene color, a selected layer or any color you type.
- Uses the limits of WCAG 2.2: 4.5:1 for text (you can switch to 7:1 or 3:1) and 3:1 for shapes.
- **Show** selects the layer and moves the timeline to the frame with the lowest contrast.
- **Fix color** changes a solid color to the closest lighter or darker shade that passes. Undo in Lottie Creator brings the old color back.

## What it does not do

It does not count opacity, blend modes or images, and it does not know which layers overlap. Hidden layers are skipped. Layers of a nested scene are checked after you open that scene. Gradients are checked, but not changed.

The plugin makes no network requests and collects no data. One link opens the [color contrast checker by ArteonTools](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) in the browser when you click it.

## Try it

Open Lottie Creator, go to **Plugins**, click **+**, choose **Or upload a Plugin ZIP file** and pick [contrast-check-lottie-creator-1.0.0.zip](../downloads/contrast-check-lottie-creator-1.0.0.zip). No account is needed for this.

## Build and test

```bash
./build.sh
node --test test/core.test.cjs
```

MIT licence. Made with AI assistance and tested in Lottie Creator.
