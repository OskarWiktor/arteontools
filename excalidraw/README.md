# Paper, Card and Envelope Sizes for Excalidraw

This library has 16 print formats for [Excalidraw](https://excalidraw.com): A2 to A6, a DL flyer, US Letter, Legal and Tabloid, business cards for Europe, the US and Japan, and four envelopes.

All items share one scale, where 2 pixels are 1 millimetre, so you can lay a card on a sheet and see how they compare. The black line is the trimmed edge. On sheets and cards, the dashed red line is the bleed and the dotted blue line is the safe area. Bleed is 3 mm on metric formats and 1/8 inch on US formats. Your printer may ask for other values.

To use it, open the library panel in Excalidraw, choose Open and pick `paper-sizes.excalidrawlib`.

`node build.cjs` writes the file again and needs Playwright. The script was written with the help of Claude, an AI assistant, and the library was tested in Excalidraw.

To turn these sizes into pixels for print, use the [centimetres to pixels converter](https://arteontools.com). The license is MIT.
