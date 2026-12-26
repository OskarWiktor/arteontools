# ColorContrastRatio for the Wolfram Language

[ColorContrastRatio.wl](ColorContrastRatio.wl) computes the WCAG contrast ratio of a text color and a background color.

```wolfram
ColorContrastRatio[Black, White]                             (* 21. *)
ColorContrastRatio[RGBColor["#767676"], White, "Levels"]     (* AA True, AAA False, AALargeText True, AAALargeText True *)
ColorContrastRatio[White] /@ {Red, Orange, Blue}             (* {3.99848, 2.52597, 8.59247} *)
```

Colors can come from any color space that `ColorQ` accepts. Semi-transparent colors are blended with what is behind them
first, and a semi-transparent background is blended with white.

Tested in Wolfram Cloud 15.0.1. The results match an independent implementation of the WCAG formula on 60 pairs of opaque
and semi-transparent colors. Written with AI assistance. MIT license, see [LICENSE](LICENSE). More tools:
[ArteonTools](https://arteontools.com)

[ColorContrastFromFirstPrinciples.nb](ColorContrastFromFirstPrinciples.nb) is a teaching notebook that builds the ratio from
its definition, finds the lightest gray that passes on white and tests a small palette. Its outputs were computed in Wolfram
Cloud 15.0.
