# ColorContrast for Delphi and Free Pascal

One unit that measures the contrast between two colors according to WCAG 2, the accessibility standard, and picks black or white text for any background. It uses the `TColor` layout and needs neither the VCL nor the LCL.

Copy `ColorContrast.pas` to your project and add it to the `uses` clause:

```pascal
uses
  ColorContrast;

procedure TMainForm.ApplyPanelColor(Color: TColor);
begin
  Panel.Color := Color;
  Panel.Font.Color := ReadableTextColor(ColorToRGB(Color));
end;
```

## Functions

| Function | Result |
| --- | --- |
| `ContrastRatio(First, Second)` | Contrast from 1 to 21 |
| `ReadableTextColor(Background)` | `ccBlack` or `ccWhite`, whichever is easier to read |
| `PassesAA(Text, Background, LargeText)` | True when the pair meets level AA |
| `TryHexToColor(Hex, Color)` | Converts `#RGB` or `#RRGGBB` to a `TColor` value |
| `RelativeLuminance(Color)` | Luminance from 0 to 1 |

Convert system colors such as `clBtnFace` with `ColorToRGB` first.

## Tests

The tests run with Free Pascal 3.2 in Delphi mode:

```sh
fpc TestColorContrast.dpr && ./TestColorContrast
```

The unit has not been compiled with Embarcadero Delphi yet. If you find a problem there, please open an issue.

## Links

- [Color contrast checker in the browser](https://arteontools.com/colours/palettes-contrast/color-contrast-checker)
- [All ArteonTools libraries and plugins](https://github.com/OskarWiktor/arteontools)
