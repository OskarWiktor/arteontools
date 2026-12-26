# designcalc for Ada

An Ada library for people who prepare graphics and websites. It checks the WCAG contrast of two colors, converts print sizes to pixels at a given DPI and back, and turns pixels into rem. It has no dependencies.

```ada
with Ada.Text_IO; use Ada.Text_IO;
with Designcalc;  use Designcalc;

procedure Demo is
   Ratio : constant Long_Float :=
     Contrast_Ratio (To_Color ("#ffffff"), To_Color ("#1d4ed8"));
   A4    : constant Pixel_Size := Print_Pixels (21.0, 29.7, Centimeter, 300.0);
begin
   Put_Line (Format_Ratio (Ratio));                      --  6.70:1
   Put_Line (Level'Image (Normal_Text_Level (Ratio)));   --  AA
   Put_Line (A4.Width'Image & " x" & A4.Height'Image);   --  2480 x 3508
   Put_Line (Long_Float'Image (Px_To_Rem (18.0)));       --  1.12500000000000E+00
end Demo;
```

Add it to an Alire project from this repository:

```shell
alr with designcalc --use=https://github.com/OskarWiktor/arteontools.git --subdir=ada/designcalc
```

`To_Color` reads `#1d4ed8`, `1d4ed8` and `fff` and raises `Invalid_Color` for anything else. The other functions raise `Invalid_Value` when a number is not above 0 and up to 1,000,000, or when a print is smaller than one pixel. `Format_Ratio` cuts to two decimals, not rounding, so a pair that fails AA never shows 4.50:1.

Run the tests with `alr build && ./bin/tests` in `designcalc/tests`. Tested with GNAT 16 through Alire 2.1, in the development and release profiles.

## Links

The same calculations with more options and a preview are on [ArteonTools](https://arteontools.com):

- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker)
- [Source code](https://github.com/OskarWiktor/arteontools/tree/main/ada)

License: MIT
