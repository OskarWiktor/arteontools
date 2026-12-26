# ColorContrast

A small C++ library that picks a readable text color for any background on a color display. It measures contrast according to WCAG, the accessibility standard, and works with RGB565 and 24-bit colors. It needs no display driver, so you can use it with TFT_eSPI, Adafruit GFX, LVGL or your own code.

## Installation

For PlatformIO, add the library to `platformio.ini`:

```ini
lib_deps = arteontools/ColorContrast
```

For Particle, add it to your project with the command line tool or in the Web IDE:

```sh
particle library add ColorContrast
```

For ESP-IDF 5.0 or newer, add it to `main/idf_component.yml`:

```yaml
dependencies:
  colorcontrast:
    git: https://github.com/OskarWiktor/arteontools.git
    path: platformio
```

The project in [examples/idf_readable_text](examples/idf_readable_text) prints the text color and the contrast for four backgrounds.

## Readable text on any background

```cpp
#include <ColorContrast.h>

uint16_t background = 0x001F;  // blue
uint16_t text = colorcontrast::readableOn565(background);

tft.fillScreen(background);
tft.setTextColor(text);  // 0xFFFF, white
```

The function returns black or white, whichever has more contrast. One of the two always reaches at least 4.5:1, the level that WCAG asks for in normal text.

## Check your own colors

```cpp
using namespace colorcontrast;

float contrast = ratio(fromHex(0xFFFFFF), fromHex(0x1D4ED8));  // about 6.7
bool readable = contrast >= kNormalText;
```

| Function | Result |
| --- | --- |
| `fromRgb565(value)` | color from a 16-bit display value |
| `fromHex(value)` | color from a value written like in HTML |
| `toRgb565(color)` | nearest 16-bit display value |
| `luminance(color)` | relative luminance from 0 to 1 |
| `ratio(first, second)` | contrast from 1 to 21 |
| `readableOn(background)` | black or white as a `Color` |
| `readableOn565(background)` | `0x0000` or `0xFFFF` |

| Limit | Contrast |
| --- | --- |
| `kLargeText` | 3 |
| `kNormalText` | 4.5 |
| `kStrictLargeText` | 4.5 |
| `kStrictNormalText` | 7 |

The numbers assume a display that shows sRGB colors. A cheap panel, a low backlight or sunlight lowers the real contrast, so check important screens on the device too.

## Example: a contrast checker with two LEDs

[examples/ContrastLeds](examples/ContrastLeds) reads two colors from the Serial Monitor and prints their contrast. A green LED on pin 8 means at least 4.5:1, a red LED on pin 9 means less. Give each LED a 220 Ω resistor.

## Tests

`pio test -e native` runs the tests on the computer, and `pio test -e uno --without-uploading` runs them on a simulated Arduino Uno.

## Links

- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) in the browser, to try colors before you write code
- [ArteonTools](https://arteontools.com)

License: MIT
