// Type two colors in the Serial Monitor. The green LED means that normal text in one
// color is readable on the other, the red LED means that the contrast is too low.

#include <ColorContrast.h>

const uint8_t GREEN_LED = 8;  // on: normal text is readable (4.5:1 or more)
const uint8_t RED_LED = 9;    // on: the pair is too weak

void setup() {
  pinMode(GREEN_LED, OUTPUT);
  pinMode(RED_LED, OUTPUT);
  Serial.begin(9600);
  Serial.setTimeout(200);
  Serial.println(F("Type two colors, for example: ffffff 1d4ed8"));
}

// Reads RGB written like in HTML. The # sign is optional.
bool parseHex(String text, uint32_t &value) {
  if (text.startsWith("#")) text.remove(0, 1);
  if (text.length() != 6) return false;
  for (uint8_t i = 0; i < 6; i++) {
    if (!isHexadecimalDigit(text[i])) return false;
  }
  value = strtoul(text.c_str(), nullptr, 16);
  return true;
}

void loop() {
  if (!Serial.available()) return;

  String line = Serial.readStringUntil('\n');
  line.trim();
  if (line.length() == 0) return;

  const int space = line.indexOf(' ');
  String first = line.substring(0, space);
  String second = space < 0 ? String() : line.substring(space + 1);
  second.trim();

  uint32_t text, background;
  if (space < 0 || !parseHex(first, text) || !parseHex(second, background)) {
    digitalWrite(GREEN_LED, LOW);
    digitalWrite(RED_LED, LOW);
    Serial.println(F("I need two colors with six digits each, for example: ffffff 1d4ed8"));
    return;
  }

  using namespace colorcontrast;
  const float contrast = ratio(fromHex(text), fromHex(background));
  const bool readable = contrast >= kNormalText;
  digitalWrite(GREEN_LED, readable ? HIGH : LOW);
  digitalWrite(RED_LED, readable ? LOW : HIGH);

  Serial.print(contrast);
  Serial.print(F(":1, "));
  if (readable) {
    Serial.println(F("readable"));
  } else if (contrast >= kLargeText) {
    Serial.println(F("only for large text"));
  } else {
    Serial.println(F("too weak"));
  }
}
