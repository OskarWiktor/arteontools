# libcolorcontrast

A small C++ library without dependencies that measures the contrast of two colors and picks readable text for any background. It follows WCAG, the accessibility standard, and works with 24-bit colors and RGB565 display colors.

## Installation

In a [build2](https://build2.org) project, add the package to your `manifest`:

```
depends: libcolorcontrast ^1.0.0
```

Then import the library in your `buildfile`:

```
import libs = libcolorcontrast%lib{colorcontrast}
```

## Usage

```cpp
#include <libcolorcontrast/colorcontrast.hxx>

using namespace colorcontrast;

float contrast = ratio(fromHex(0xFFFFFF), fromHex(0x1D4ED8));  // about 6.7
bool readable = contrast >= kNormalText;                       // true

Color text = readableOn(fromHex(0x1D4ED8));                    // white
std::uint16_t pixel = readableOn565(0xFFE0);                   // 0x0000, black on yellow
```

| Constant | Contrast | When it applies |
| --- | --- | --- |
| `kNormalText` | 4.5 | normal text, level AA |
| `kLargeText` | 3 | large text, level AA |
| `kStrictNormalText` | 7 | normal text, level AAA |
| `kStrictLargeText` | 4.5 | large text, level AAA |

`readableOn` returns black or white, whichever has more contrast. One of the two always reaches at least 4.5.

For Arduino, ESP32 and Particle boards there is a [version without the C++ standard library](https://github.com/OskarWiktor/arteontools/tree/main/platformio).

To check a single pair of colors with a preview, use the [color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) on [ArteonTools](https://arteontools.com).


## Building with CMake

The library also builds with CMake 3.16 or newer, for projects that do not use build2:

```sh
cmake -S cpp -B build -DBUILD_SHARED_LIBS=OFF
cmake --build build
ctest --test-dir build
cmake --install build --prefix /usr/local
```

After installing, use it with `find_package(colorcontrast CONFIG REQUIRED)` and link `colorcontrast::colorcontrast`.

License: MIT
