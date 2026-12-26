# designcalc for GNU Octave

Calculators for people who prepare graphics and websites. The package checks the WCAG contrast of two colors, converts print sizes to pixels at a given DPI and back, and turns pixels into rem. It runs on your computer and sends nothing anywhere.

```octave
pkg install "https://raw.githubusercontent.com/OskarWiktor/arteontools/main/downloads/designcalc-1.0.0.tar.gz"
pkg load designcalc

contrast_level ("#ffffff", "#1d4ed8")
% 6.70:1
% Normal text: AA
% Large text: AAA

print_pixels (21, 29.7, "cm", 300)   % 2480 3508
print_size (3000, 2000, 300, "in")   % 10.0000 6.6667
px2rem ([12 18 24])                  % 0.7500 1.1250 1.5000
```

| Function | Result |
| --- | --- |
| `contrast_ratio (text, background)` | WCAG contrast ratio from 1 to 21 |
| `contrast_level (text, background)` | Level for normal and large text: AAA, AA or fail |
| `print_pixels (width, height, unit, dpi)` | Pixels a print needs, unit `mm`, `cm`, `in` or `pt` |
| `print_size (width, height, dpi, unit)` | Print size of an image given in pixels, in cm unless you pick another unit |
| `px2rem (px, base)` | Pixels in rem, the base is 16 if you leave it out |

Write a color as `#1d4ed8`, `1d4ed8`, `fff` or `[29 78 216]`. Numbers can also be strings with a decimal comma, such as `"29,7"`. A wrong value raises an error that says what to fix.

Every function has help text (`help print_pixels`) and built-in tests: `pkg test designcalc`. Tested on GNU Octave 8.4.

## Links

The same calculations with more options and a preview are on [ArteonTools](https://arteontools.com):

- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker)
- [Source code](https://github.com/OskarWiktor/arteontools/tree/main/octave)

License: MIT
