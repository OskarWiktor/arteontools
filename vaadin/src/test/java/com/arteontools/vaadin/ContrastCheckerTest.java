package com.arteontools.vaadin;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.arteontools.designcalc.Contrast;
import com.vaadin.flow.component.Component;
import com.vaadin.flow.component.html.Input;
import com.vaadin.flow.component.textfield.TextField;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Stream;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

class ContrastCheckerTest {

  private static Stream<Component> all(Component component) {
    return Stream.concat(
        Stream.of(component), component.getChildren().flatMap(ContrastCheckerTest::all));
  }

  private static List<TextField> fields(ContrastChecker checker) {
    return all(checker).filter(TextField.class::isInstance).map(TextField.class::cast).toList();
  }

  private static String text(ContrastChecker checker) {
    return checker.getElement().getTextRecursively();
  }

  @Test
  void startsWithBlackOnWhite() {
    ContrastChecker checker = new ContrastChecker();
    assertEquals("21.00:1", checker.getContrast().orElseThrow().toString());
    assertTrue(text(checker).contains("Contrast: 21.00:1"), text(checker));
    assertTrue(text(checker).contains("Normal text: AAA"));
  }

  @Test
  void normalizesColors() {
    ContrastChecker checker = new ContrastChecker("1D4ED8", "fff");
    assertEquals("#1d4ed8", checker.getTextColor());
    assertEquals("#ffffff", checker.getBackgroundColor());
    assertEquals("#1d4ed8", fields(checker).get(0).getValue());
  }

  @Test
  void showsFailAndLargeTextSeparately() {
    ContrastChecker checker = new ContrastChecker("#949494", "#ffffff");
    assertEquals(Contrast.Level.FAIL, checker.getContrast().orElseThrow().normalText());
    assertTrue(text(checker).contains("Normal text: Fail"));
    assertTrue(text(checker).contains("Large text: AA"));
  }

  @ParameterizedTest
  @ValueSource(strings = {"", " ", "red", "#12", "#12345", "#gggggg", "12 34 56", "<b>", "żółty"})
  void rejectsWhatIsNotAColor(String value) {
    ContrastChecker checker = new ContrastChecker("#111111", "#ffffff");
    TextField field = fields(checker).get(0);
    field.setValue(value);
    assertTrue(field.isInvalid());
    assertTrue(checker.getContrast().isEmpty());
    assertTrue(text(checker).contains("Contrast: -"));
    assertEquals(value, field.getValue(), "the text of the user stays");
    assertEquals("#111111", checker.getTextColor());
  }

  @Test
  void recoversAfterAWrongValue() {
    ContrastChecker checker = new ContrastChecker();
    TextField field = fields(checker).get(1);
    field.setValue("nope");
    fields(checker).get(0).setValue("#333");
    assertTrue(checker.getContrast().isEmpty(), "the other field is still wrong");
    assertEquals("nope", field.getValue());
    field.setValue(" FFF ");
    assertFalse(field.isInvalid());
    assertEquals("#ffffff", field.getValue());
    assertEquals("12.63:1", checker.getContrast().orElseThrow().toString());
  }

  @Test
  void setterClearsAWrongValueEvenWhenTheColorIsTheSame() {
    ContrastChecker checker = new ContrastChecker();
    TextField field = fields(checker).get(0);
    field.setValue("nope");
    checker.setTextColor("#000");
    assertFalse(field.isInvalid());
    assertEquals("#000000", field.getValue());
  }

  @Test
  void setterRefusesWhatIsNotAColor() {
    ContrastChecker checker = new ContrastChecker();
    assertThrows(IllegalArgumentException.class, () -> checker.setTextColor("red"));
    assertThrows(IllegalArgumentException.class, () -> checker.setBackgroundColor(null));
    assertThrows(IllegalArgumentException.class, () -> new ContrastChecker("x", "fff"));
    assertEquals("#000000", checker.getTextColor());
  }

  @Test
  void firesOneEventPerChange() {
    ContrastChecker checker = new ContrastChecker();
    List<String> events = new ArrayList<>();
    var registration =
        checker.addColorChangeListener(
            event -> events.add(event.getTextColor() + " " + event.getBackgroundColor()));
    checker.setTextColor("#1d4ed8");
    checker.setTextColor("1D4ED8");
    fields(checker).get(1).setValue("eee");
    fields(checker).get(1).setValue("wrong");
    registration.remove();
    checker.setTextColor("#000");
    assertEquals(List.of("#1d4ed8 #ffffff", "#1d4ed8 #eeeeee"), events);
  }

  @Test
  void pickerAndFieldStayTogether() {
    ContrastChecker checker = new ContrastChecker();
    Input picker = (Input) fields(checker).get(0).getPrefixComponent();
    picker.setValue("#336699");
    assertEquals("#336699", checker.getTextColor());
    assertEquals("#336699", fields(checker).get(0).getValue());
    checker.setTextColor("#123456");
    assertEquals("#123456", picker.getValue());
  }

  @Test
  void translates() {
    ContrastChecker checker = new ContrastChecker("#777", "#fff");
    checker.setI18n(
        new ContrastCheckerI18n()
            .setTextColor("Textfarbe")
            .setContrast("Kontrast")
            .setNormalText("Normaler Text")
            .setFail("Nicht bestanden"));
    assertEquals("Textfarbe", fields(checker).get(0).getLabel());
    assertTrue(text(checker).contains("Kontrast: 4.47:1"), text(checker));
    assertTrue(text(checker).contains("Normaler Text: Nicht bestanden"));
    assertThrows(NullPointerException.class, () -> checker.setI18n(null));
  }

  @Test
  void survivesSessionSerialization() throws Exception {
    ByteArrayOutputStream bytes = new ByteArrayOutputStream();
    new ObjectOutputStream(bytes).writeObject(new ContrastChecker("#777", "#fff"));
    Object copy = new ObjectInputStream(new ByteArrayInputStream(bytes.toByteArray())).readObject();
    assertEquals("#777777", ((ContrastChecker) copy).getTextColor());
  }
}
