#include <ColorContrast.h>
#include <unity.h>

#ifdef ARDUINO
#include <Arduino.h>
#endif

#ifdef __AVR__
#include <avr/sleep.h>
#endif

using namespace colorcontrast;

void setUp() {}
void tearDown() {}

void test_known_ratios() {
  TEST_ASSERT_FLOAT_WITHIN(0.01f, 21.0f, ratio(kBlack, kWhite));
  TEST_ASSERT_FLOAT_WITHIN(0.01f, 21.0f, ratio(kWhite, kBlack));
  TEST_ASSERT_FLOAT_WITHIN(0.001f, 1.0f, ratio(fromHex(0x336699), fromHex(0x336699)));
  TEST_ASSERT_FLOAT_WITHIN(0.01f, 4.54f, ratio(fromHex(0x767676), kWhite));
  TEST_ASSERT_FLOAT_WITHIN(0.01f, 4.48f, ratio(fromHex(0x777777), kWhite));
  TEST_ASSERT_FLOAT_WITHIN(0.01f, 6.70f, ratio(fromHex(0x1D4ED8), kWhite));
}

void test_limits() {
  TEST_ASSERT_TRUE(ratio(fromHex(0x767676), kWhite) >= kNormalText);
  TEST_ASSERT_FALSE(ratio(fromHex(0x777777), kWhite) >= kNormalText);
}

void test_rgb565_ends() {
  const Color white = fromRgb565(0xFFFF);
  TEST_ASSERT_EQUAL_UINT8(255, white.red);
  TEST_ASSERT_EQUAL_UINT8(255, white.green);
  TEST_ASSERT_EQUAL_UINT8(255, white.blue);
  const Color red = fromRgb565(0xF800);
  TEST_ASSERT_EQUAL_UINT8(255, red.red);
  TEST_ASSERT_EQUAL_UINT8(0, red.green);
  TEST_ASSERT_EQUAL_UINT8(0, red.blue);
}

void test_rgb565_round_trip() {
#ifdef ARDUINO
  const uint32_t step = 37;
#else
  const uint32_t step = 1;
#endif
  for (uint32_t value = 0; value <= 0xFFFF; value += step) {
    const uint16_t color = static_cast<uint16_t>(value);
    TEST_ASSERT_EQUAL_HEX16(color, toRgb565(fromRgb565(color)));
  }
}

void test_hex_ignores_extra_bits() {
  const Color color = fromHex(0xFF123456);
  TEST_ASSERT_EQUAL_HEX8(0x12, color.red);
  TEST_ASSERT_EQUAL_HEX8(0x34, color.green);
  TEST_ASSERT_EQUAL_HEX8(0x56, color.blue);
}

void test_readable_on() {
  TEST_ASSERT_EQUAL_HEX16(0xFFFF, readableOn565(0x0000));
  TEST_ASSERT_EQUAL_HEX16(0x0000, readableOn565(0xFFFF));
  TEST_ASSERT_EQUAL_HEX16(0xFFFF, readableOn565(0x001F));
  TEST_ASSERT_EQUAL_HEX16(0x0000, readableOn565(0xFFE0));
  TEST_ASSERT_EQUAL_HEX16(0x0000, readableOn565(0x07E0));
}

void test_black_or_white_always_passes() {
  for (uint16_t grey = 0; grey < 256; ++grey) {
    const uint8_t channel = static_cast<uint8_t>(grey);
    const Color background = {channel, channel, channel};
    TEST_ASSERT_TRUE(ratio(readableOn(background), background) >= kNormalText);
  }
}

int runTests() {
  UNITY_BEGIN();
  RUN_TEST(test_known_ratios);
  RUN_TEST(test_limits);
  RUN_TEST(test_rgb565_ends);
  RUN_TEST(test_rgb565_round_trip);
  RUN_TEST(test_hex_ignores_extra_bits);
  RUN_TEST(test_readable_on);
  RUN_TEST(test_black_or_white_always_passes);
  return UNITY_END();
}

#ifdef ARDUINO
void setup() {
  runTests();
#ifdef __AVR__
  // Sleeping without interrupts ends the simulation.
  Serial.flush();
  cli();
  sleep_enable();
  sleep_cpu();
#endif
}
void loop() {}
#else
int main() { return runTests(); }
#endif
