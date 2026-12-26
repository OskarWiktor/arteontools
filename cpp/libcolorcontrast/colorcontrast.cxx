#include <libcolorcontrast/colorcontrast.hxx>

#include <cmath>

namespace colorcontrast {

namespace {

float linear(std::uint8_t channel) {
  const float value = channel / 255.0f;
  if (value <= 0.04045f) {
    return value / 12.92f;
  }
  return std::pow((value + 0.055f) / 1.055f, 2.4f);
}

std::uint8_t widen(std::uint16_t value, std::uint8_t maximum) {
  return static_cast<std::uint8_t>((value * 255u + maximum / 2) / maximum);
}

std::uint16_t narrow(std::uint8_t value, std::uint8_t maximum) {
  return static_cast<std::uint16_t>((static_cast<std::uint16_t>(value) * maximum + 127u) / 255u);
}

}  // namespace

Color fromRgb565(std::uint16_t value) {
  return {widen(value >> 11, 31), widen((value >> 5) & 0x3F, 63), widen(value & 0x1F, 31)};
}

Color fromHex(std::uint32_t value) {
  return {static_cast<std::uint8_t>(value >> 16), static_cast<std::uint8_t>(value >> 8),
          static_cast<std::uint8_t>(value)};
}

std::uint16_t toRgb565(Color color) {
  return static_cast<std::uint16_t>(narrow(color.red, 31) << 11 | narrow(color.green, 63) << 5 |
                               narrow(color.blue, 31));
}

float luminance(Color color) {
  return 0.2126f * linear(color.red) + 0.7152f * linear(color.green) +
         0.0722f * linear(color.blue);
}

float ratio(Color first, Color second) {
  const float a = luminance(first) + 0.05f;
  const float b = luminance(second) + 0.05f;
  return a > b ? a / b : b / a;
}

Color readableOn(Color background) {
  return ratio(background, kWhite) >= ratio(background, kBlack) ? kWhite : kBlack;
}

std::uint16_t readableOn565(std::uint16_t background) {
  return toRgb565(readableOn(fromRgb565(background)));
}

}  // namespace colorcontrast
