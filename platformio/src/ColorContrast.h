#pragma once

#include <stdint.h>

/** Contrast of two colors, measured the way WCAG 2 defines it. */
namespace colorcontrast {

/** The lowest contrast that WCAG asks for. */
constexpr float kNormalText = 4.5f;
constexpr float kLargeText = 3.0f;
constexpr float kStrictNormalText = 7.0f;
constexpr float kStrictLargeText = 4.5f;

struct Color {
  uint8_t red;
  uint8_t green;
  uint8_t blue;
};

constexpr Color kBlack = {0, 0, 0};
constexpr Color kWhite = {255, 255, 255};

/** Reads a 16-bit display color. Full channels become 255, not 248. */
Color fromRgb565(uint16_t value);

/** Reads a color written like in HTML, for example 0x1D4ED8. */
Color fromHex(uint32_t value);

/** Returns the nearest 16-bit display color. */
uint16_t toRgb565(Color color);

/** Relative luminance from 0 (black) to 1 (white). */
float luminance(Color color);

/** Contrast from 1 (same luminance) to 21 (black on white). */
float ratio(Color first, Color second);

/** Returns black or white, whichever has more contrast with the background. */
Color readableOn(Color background);

/** The same for 16-bit display colors: returns 0x0000 or 0xFFFF. */
uint16_t readableOn565(uint16_t background);

}  // namespace colorcontrast
