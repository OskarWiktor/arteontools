# Contrast Check for Pale Moon

An extension that finds text on the current page that is hard to read. **Tools > Check Text Contrast** opens a list of
texts below the WCAG AA level with their contrast ratio, text color and background. Selecting a row scrolls the page to
the text and draws a frame around it.

- Normal text needs a ratio of 4.5:1, large text 3:1 (18 pt, or 14 pt bold).
- Colors with transparency are blended with the background first.
- Texts on images and gradients and texts in partly transparent elements are counted but not checked, because their
  background has no single color.
- Everything runs in the browser. The extension sends no data.

Texts inside frames, form fields and pictures are not checked.

## Build and test

`sh build.sh` writes `downloads/arteontools-palemoon-1.0.0.xpi`. [test/page.html](test/page.html) has a paragraph for each
case, and the text says what the result should be. Tested on Pale Moon 35.1.1 for Linux (GTK 3).

The extension was written with AI assistance. MIT license. More tools: [ArteonTools](https://arteontools.com)
