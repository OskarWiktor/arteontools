package com.arteontools.designcalc;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.util.Locale;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.NullSource;
import org.junit.jupiter.params.provider.ValueSource;

class DesigncalcTest {

  @ParameterizedTest
  @CsvSource({
    "000, fff, 21.00:1, AAA, AAA",
    "'#336699', 369, 1.00:1, FAIL, FAIL",
    "'#767676', '#FFFFFF', 4.54:1, AA, AAA",
    "'#777', '#fff', 4.47:1, FAIL, AA",
    "fff, 1d4ed8, 6.70:1, AA, AAA",
  })
  void contrast(
      String first, String second, String text, Contrast.Level normal, Contrast.Level large) {
    Contrast contrast = Contrast.between(Color.hex(first), Color.hex(second));
    assertEquals(text, contrast.toString());
    assertEquals(normal, contrast.normalText());
    assertEquals(large, contrast.largeText());
    assertEquals(
        contrast.ratio(), Contrast.between(Color.hex(second), Color.hex(first)).ratio());
  }

  @ParameterizedTest
  @NullSource
  @ValueSource(
      strings = {"", " ", "#", "red", "#12", "#12345", "1234567", "##fff", "żół", "#ffg", "-12",
        "#fff\n", "+ff", "٣٣٣"})
  void wrongColors(String text) {
    assertThrows(IllegalArgumentException.class, () -> Color.hex(text));
  }

  @Test
  void colorsAreValues() {
    assertEquals(Color.rgb(29, 78, 216), Color.hex("#1D4ED8"));
    assertEquals(Color.hex("fff").hashCode(), Color.rgb(255, 255, 255).hashCode());
    assertEquals("#000a00", Color.rgb(0, 10, 0).toString());
    assertThrows(IllegalArgumentException.class, () -> Color.rgb(0, 256, 0));
    assertThrows(IllegalArgumentException.class, () -> Color.rgb(-1, 0, 0));
    assertThrows(NullPointerException.class, () -> Contrast.between(null, Color.hex("fff")));
  }

  @Test
  void textDoesNotDependOnTheLanguageOfTheComputer() {
    Locale before = Locale.getDefault();
    try {
      Locale.setDefault(Locale.forLanguageTag("ar-EG"));
      assertEquals(
          "21.00:1", Contrast.between(Color.hex("000"), Color.hex("fff")).toString());
      assertEquals("#1d4ed8", Color.hex("1d4ed8").toString());
    } finally {
      Locale.setDefault(before);
    }
  }

  @Test
  void paperAndPixels() {
    assertEquals(2480, LengthUnit.MILLIMETER.toPixels(210, 300));
    assertEquals(3508, LengthUnit.CENTIMETER.toPixels(29.7, 300));
    assertEquals(2550, LengthUnit.INCH.toPixels(8.5, 300));
    assertEquals(96, LengthUnit.POINT.toPixels(72, 96));
    assertEquals(25.4, LengthUnit.CENTIMETER.fromPixels(3000, 300), 1e-9);
    assertEquals(72, LengthUnit.POINT.fromPixels(96, 96), 1e-9);
  }

  @Test
  void rem() {
    assertEquals(1.125, Rem.fromPixels(18));
    assertEquals(1.8, Rem.fromPixels(18, 10));
    assertEquals(24, Rem.toPixels(1.5, 16));
  }

  @ParameterizedTest
  @ValueSource(doubles = {0, -3, Double.NaN, Double.POSITIVE_INFINITY})
  void wrongNumbers(double value) {
    assertThrows(IllegalArgumentException.class, () -> Rem.fromPixels(value));
    assertThrows(IllegalArgumentException.class, () -> Rem.fromPixels(16, value));
    assertThrows(IllegalArgumentException.class, () -> LengthUnit.INCH.toPixels(value, 300));
    assertThrows(IllegalArgumentException.class, () -> LengthUnit.INCH.fromPixels(10, value));
  }
}
