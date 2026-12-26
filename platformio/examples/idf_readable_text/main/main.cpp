#include <cinttypes>
#include <cstdio>

#include "ColorContrast.h"

extern "C" void app_main() {
  const uint16_t backgrounds[] = {0x001F, 0xFFE0, 0x07E0, 0x7BEF};
  for (const uint16_t background : backgrounds) {
    const uint16_t text = colorcontrast::readableOn565(background);
    const float ratio =
        colorcontrast::ratio(colorcontrast::fromRgb565(text), colorcontrast::fromRgb565(background));
    std::printf("background 0x%04" PRIX16 ", text 0x%04" PRIX16 ", contrast %.2f\n", background, text,
                static_cast<double>(ratio));
  }
}
