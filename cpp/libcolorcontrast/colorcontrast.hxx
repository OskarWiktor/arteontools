#pragma once

#include <cstdint>

#include <libcolorcontrast/export.hxx>

/** Contrast of two colors, measured the way WCAG 2 defines it. */
namespace colorcontrast {

/** The lowest contrast that WCAG asks for. */
constexpr float kNormalText = 4.5f;
constexpr float kLargeText = 3.0f;
constexpr float kStrictNormalText = 7.0f;
constexpr float kStrictLargeText = 4.5f;

struct Color {
  std::uint8_t red;
  std::uint8_t green;
  std::uint8_t blue;
};

constexpr Color kBlack = {0, 0, 0};
constexpr Color kWhite = {255, 255, 255};

/** Reads a 16-bit display color. Full channels become 255, not 248. */
LIBCOLORCONTRAST_SYMEXPORT Color fromRgb565(std::uint16_t value);

/** Reads a color written like in HTML, for example 0x1D4ED8. */
LIBCOLORCONTRAST_SYMEXPORT Color fromHex(std::uint32_t value);

/** Returns the nearest 16-bit display color. */
LIBCOLORCONTRAST_SYMEXPORT std::uint16_t toRgb565(Color color);

/** Relative luminance from 0 (black) to 1 (white). */
LIBCOLORCONTRAST_SYMEXPORT float luminance(Color color);

/** Contrast from 1 (same luminance) to 21 (black on white). */
LIBCOLORCONTRAST_SYMEXPORT float ratio(Color first, Color second);

/** Returns black or white, whichever has more contrast with the background. */
LIBCOLORCONTRAST_SYMEXPORT Color readableOn(Color background);

/** The same for 16-bit display colors: returns 0x0000 or 0xFFFF. */
LIBCOLORCONTRAST_SYMEXPORT std::uint16_t readableOn565(std::uint16_t background);

}  // namespace colorcontrast
