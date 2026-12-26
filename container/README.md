# designcalc

A small command for people who prepare graphics and websites. It checks the contrast of two colors according to WCAG, converts paper sizes to pixels and back, and turns pixels into rem.

Build the image first, see [BUILD.md](BUILD.md). It holds one static program of about 0.5 MB and nothing else. It runs without root rights, needs no network and sends nothing anywhere.

```shell
docker run --rm --network none designcalc contrast "#ffffff" "#1d4ed8"
```

```
6.70:1
Normal text: AA
Large text: AAA
```

## Commands

| Command | Result |
| --- | --- |
| `contrast TEXT BACKGROUND` | Contrast and the level for normal and large text |
| `pixels WIDTH HEIGHT UNIT DPI` | Pixels that a print needs. The unit is `mm`, `cm`, `in` or `pt` |
| `size WIDTH HEIGHT DPI` | Print size of an image given in pixels |
| `rem PIXELS [BASE]` | Pixels in rem. The base is 16 if you leave it out |

When a value is wrong, the command explains why and ends with exit code 2, so you can use it to stop a build.

## Links

The same calculations with a preview are on [ArteonTools](https://arteontools.com), for example in the [color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker). The source code is on [GitHub](https://github.com/OskarWiktor/arteontools/tree/main/wasmer).

The program was written with AI assistance. License: MIT.
