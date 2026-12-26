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

## Lazarus package

`colorcontrast_lazarus.lpk` adds `TContrastLabel` to the Misc tab of the component palette. It works like `TLabel`, but draws its caption in black or white, whichever has the higher contrast with the color behind it. When you change the color of the form or panel, the caption follows.

1. In Lazarus choose Package > Open Package File (.lpk) and open `colorcontrast_lazarus.lpk`.
2. Choose Use > Install and let Lazarus rebuild the IDE.
3. Place a `TContrastLabel` on a form. `demo/contrastdemo.lpi` shows it in action.

`BackgroundColor`, `TextColor` and `Contrast` return the colors in use and their ratio. A disabled label keeps the standard gray look. The label reads the `Color` of its parent, so it does not see a gradient or an image painted there.

## Tests

The tests run with Free Pascal 3.2 in Delphi mode:

```sh
fpc TestColorContrast.dpr && ./TestColorContrast
```

`TContrastLabel` was tested on Linux with Lazarus 3.0 and Free Pascal 3.2.2, using the GTK 2 and Qt 5 widget sets.

The unit has not been compiled with Embarcadero Delphi yet. If you find a problem there, please open an issue.

## Links

- [Color contrast checker in the browser](https://arteontools.com/colours/palettes-contrast/color-contrast-checker)
- [All ArteonTools libraries and plugins](https://github.com/OskarWiktor/arteontools)
