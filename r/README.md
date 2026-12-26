# designcalc for R

An R package that checks the WCAG contrast of colors, for example in the palette of a plot, and converts print sizes to pixels and pixels to rem units. Every function works on vectors. The package needs only base R.

```r
contrast_ratio("#1d4ed8")                      # 6.70 on white
wcag_level(contrast_ratio("#777777"))          # fail
length_to_px(85, "mm", dpi = 300)              # 1004
px_to_rem(18)                                  # 1.125
```

Install it with `R CMD INSTALL r` from a copy of this repository.

You can check a single pair of colors with a preview in the [color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) on [ArteonTools](https://arteontools.com).

License: MIT
