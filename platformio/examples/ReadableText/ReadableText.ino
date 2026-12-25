// Prints a readable text color and its contrast for a few backgrounds.
// Pass the value from readableOn565() to setTextColor() of your display driver.

#include <ColorContrast.h>

const uint16_t backgrounds[] = {0x001F, 0xF800, 0x07E0, 0xFFE0, 0x7BEF};

void setup() {
  Serial.begin(9600);
  while (!Serial) {
  }

  for (uint16_t background : backgrounds) {
    const uint16_t text = colorcontrast::readableOn565(background);
    const float contrast = colorcontrast::ratio(colorcontrast::fromRgb565(text),
                                                colorcontrast::fromRgb565(background));
    Serial.print(F("Background 0x"));
    Serial.print(background, HEX);
    Serial.print(text == 0xFFFF ? F(": white text, ") : F(": black text, "));
    Serial.print(contrast);
    Serial.println(F(":1"));
  }
}

void loop() {}
