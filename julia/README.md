# DesignCalc.jl

A small Julia package for people who prepare graphics and websites. It checks the WCAG contrast of two colors, converts print sizes to pixels at a given DPI and back, and turns pixels into rem. It has no dependencies.

```julia
using Pkg
Pkg.add(url = "https://github.com/OskarWiktor/arteontools.git", subdir = "julia")
```

```julia
using DesignCalc

format_ratio(contrast_ratio("#ffffff", "#1d4ed8"))   # "6.70:1"
contrast_level("#ffffff", "#1d4ed8")                 # (normal = "AA", large = "AAA")
print_pixels(21, 29.7, "cm", 300)                    # (2480, 3508)
print_size(3000, 2000, 300, "in")                    # (10.0, 6.666…)
px_to_rem(18)                                        # 1.125
```

| Function | Result |
| --- | --- |
| `contrast_ratio(text, background)` | WCAG contrast ratio from 1 to 21 |
| `contrast_level(text, background)` | Level for normal and large text: AAA, AA or fail |
| `format_ratio(ratio)` | The ratio as text, cut to two decimals so a failing pair never shows 4.50:1 |
| `print_pixels(width, height, unit, dpi)` | Pixels a print needs, unit `"mm"`, `"cm"`, `"in"` or `"pt"` |
| `print_size(width, height, dpi, unit = "cm")` | Print size of an image given in pixels |
| `px_to_rem(px, base = 16)` | Pixels in rem |

Write a color as `"#1d4ed8"`, `"1d4ed8"`, `"fff"` or `[29, 78, 216]`. Numbers can also be strings with a decimal comma, such as `"29,7"`. A wrong value throws an `ArgumentError` that says what to fix. Tested on Julia 1.10 and 1.11: run `Pkg.test("DesignCalc")`.

## Links

The same calculations with more options and a preview are on [ArteonTools](https://arteontools.com):

- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker)
- [Source code](https://github.com/OskarWiktor/arteontools/tree/main/julia)

License: MIT
