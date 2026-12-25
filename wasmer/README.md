# designcalc

A small command for people who prepare graphics and websites. It checks the contrast of two colors, converts paper sizes to pixels and back, and turns pixels into rem. It runs on your computer and sends nothing anywhere.

```shell
designcalc contrast "#ffffff" "#1d4ed8"
```

```
6.70:1
Normal text: AA
Large text: AAA
```

## Install

- From source with Rust 1.58 or newer: `cargo install --path .` in this folder.
- Without installing, through [Wasmer](https://wasmer.io/arteontools/designcalc): `wasmer run arteontools/designcalc -- help`.

## Commands

| Command | Result |
| --- | --- |
| `contrast TEXT BACKGROUND` | Contrast according to WCAG and the level for normal and large text |
| `pixels WIDTH HEIGHT UNIT DPI` | Pixels that a print needs. The unit is `mm`, `cm`, `in` or `pt` |
| `size WIDTH HEIGHT DPI` | Print size of an image given in pixels |
| `rem PIXELS [BASE]` | Pixels in rem. The base is 16 if you leave it out |

## Examples

```shell
designcalc pixels 21 29.7 cm 300
# 2480 x 3508 px

designcalc size 3000 2000 300
# 25.40 x 16.93 cm
# 10.00 x 6.67 in

designcalc rem 18
# 1.125 rem
```

Write a color as `#1d4ed8`, `1d4ed8` or `fff`. A decimal comma works in numbers too. When a value is wrong, the command explains why and ends with exit code 2.

## Links

The same calculations with more options and a preview are on [ArteonTools](https://arteontools.com):

- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker)
- [Source code](https://github.com/OskarWiktor/arteontools/tree/main/wasmer)

License: MIT
