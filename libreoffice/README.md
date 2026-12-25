# ArteonTools for Calc

A LibreOffice extension that adds six functions to Calc. They convert pixels to rem and to print sizes, and check the contrast of two colours. The extension works without an internet connection and is described in 18 languages.

[Download the .oxt file](https://github.com/OskarWiktor/arteontools/raw/main/downloads/arteontools-calc-1.0.0.oxt), open it and confirm the installation. Then restart LibreOffice. You will find the functions in the Function Wizard, in the Add-in category.

| Function | What it does | Example | Result |
| --- | --- | --- | --- |
| `PXTOREM(pixels; base size)` | Converts pixels to rem | `=PXTOREM(24)` | 1.5 |
| `REMTOPX(rem; base size)` | Converts rem to pixels | `=REMTOPX(1.5)` | 24 |
| `PXTOLENGTH(pixels; unit; dpi)` | Converts pixels to a length | `=PXTOLENGTH(2480;"mm";300)` | 209.97 |
| `LENGTHTOPX(length; unit; dpi)` | Converts a length to pixels | `=LENGTHTOPX(210;"mm";300)` | 2480.31 |
| `CONTRASTRATIO(text; background)` | Contrast ratio according to WCAG | `=CONTRASTRATIO("#767676";"#FFFFFF")` | 4.54 |
| `CONTRASTLEVEL(text; background)` | WCAG level | `=CONTRASTLEVEL("#767676";"#FFFFFF")` | AA |

- The base size is 16 pixels and the resolution is 96 DPI when you leave them out.
- The units are `mm`, `cm`, `m`, `in`, `ft`, `pt` and `pc`.
- `AA Large` means that the pair is only enough for large text, and `Fail` that it is too weak for any text.
- Put `#` in front of colour codes that you type into cells. Without it Calc turns a code such as `000000` into the number 0.
- Some language settings use a comma instead of a semicolon between the values.
- A cell shows an error when a value makes no sense, for example an unknown unit or a base size of zero.

More tools of this kind are on [arteontools.com](https://arteontools.com): the [pixels to rem converter](https://arteontools.com/print-and-screen/typographic-units/px-to-rem-converter), the [pixels to millimetres converter](https://arteontools.com/print-and-screen/pixels-and-dpi/px-to-mm-converter) and the [colour contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker).

## Requirements

LibreOffice 7.0 or newer with Python support. On some Linux systems the Python part is a separate package, for example `libreoffice-script-provider-python` in Debian and Ubuntu. Tested in LibreOffice 24.2 and 26.8.

## Building and testing

`python3 build.py <unoidl-write> <types.rdb> <offapi.rdb>` builds the package. `tests/check_in_calc.py` checks the installed functions in a running LibreOffice.

## Licence

MIT
