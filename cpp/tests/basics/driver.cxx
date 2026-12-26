#undef NDEBUG
#include <cassert>
#include <cmath>
#include <cstdint>

#include <libcolorcontrast/colorcontrast.hxx>
#include <libcolorcontrast/version.hxx>

using namespace colorcontrast;

namespace {

void knownRatios() {
  assert(std::fabs(ratio(kBlack, kWhite) - 21.0f) <= 0.01f);
  assert(std::fabs(ratio(kWhite, kBlack) - 21.0f) <= 0.01f);
  assert(std::fabs(ratio(fromHex(0x336699), fromHex(0x336699)) - 1.0f) <= 0.001f);
  assert(std::fabs(ratio(fromHex(0x767676), kWhite) - 4.54f) <= 0.01f);
  assert(std::fabs(ratio(fromHex(0x777777), kWhite) - 4.48f) <= 0.01f);
  assert(std::fabs(ratio(fromHex(0x1D4ED8), kWhite) - 6.70f) <= 0.01f);
}

void limits() {
  assert(ratio(fromHex(0x767676), kWhite) >= kNormalText);
  assert(!(ratio(fromHex(0x777777), kWhite) >= kNormalText));
}

void rgb565Ends() {
  const Color white = fromRgb565(0xFFFF);
  assert(white.red == 255);
  assert(white.green == 255);
  assert(white.blue == 255);
  const Color red = fromRgb565(0xF800);
  assert(red.red == 255);
  assert(red.green == 0);
  assert(red.blue == 0);
}

void rgb565RoundTrip() {
  for (std::uint32_t value = 0; value <= 0xFFFF; ++value) {
    const std::uint16_t color = static_cast<std::uint16_t>(value);
    assert(toRgb565(fromRgb565(color)) == color);
  }
}

void hexIgnoresExtraBits() {
  const Color color = fromHex(0xFF123456);
  assert(color.red == 0x12);
  assert(color.green == 0x34);
  assert(color.blue == 0x56);
}

void picksReadableText() {
  assert(readableOn565(0x0000) == 0xFFFF);
  assert(readableOn565(0xFFFF) == 0x0000);
  assert(readableOn565(0x001F) == 0xFFFF);
  assert(readableOn565(0xFFE0) == 0x0000);
  assert(readableOn565(0x07E0) == 0x0000);
}

void blackOrWhiteAlwaysPasses() {
  for (std::uint16_t grey = 0; grey < 256; ++grey) {
    const std::uint8_t channel = static_cast<std::uint8_t>(grey);
    const Color background = {channel, channel, channel};
    assert(ratio(readableOn(background), background) >= kNormalText);
  }
}

}  // namespace

int main() {
  knownRatios();
  limits();
  rgb565Ends();
  rgb565RoundTrip();
  hexIgnoresExtraBits();
  picksReadableText();
  blackOrWhiteAlwaysPasses();
}
