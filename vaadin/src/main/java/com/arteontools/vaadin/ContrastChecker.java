package com.arteontools.vaadin;

import com.arteontools.designcalc.Color;
import com.arteontools.designcalc.Contrast;
import com.vaadin.flow.component.ComponentEvent;
import com.vaadin.flow.component.ComponentEventListener;
import com.vaadin.flow.component.Composite;
import com.vaadin.flow.component.HasSize;
import com.vaadin.flow.component.HasStyle;
import com.vaadin.flow.component.html.Div;
import com.vaadin.flow.component.html.Input;
import com.vaadin.flow.component.html.Paragraph;
import com.vaadin.flow.component.html.Span;
import com.vaadin.flow.component.textfield.Autocapitalize;
import com.vaadin.flow.component.textfield.TextField;
import com.vaadin.flow.shared.Registration;
import java.util.Objects;
import java.util.Optional;

/**
 * Two color fields, a preview and the contrast of the pair according to WCAG 2.
 *
 * <p>The user types a color such as {@code #1d4ed8} or {@code fff}, or uses the color picker of the
 * browser. The component runs on the server and needs no JavaScript package.
 */
public class ContrastChecker extends Composite<Div> implements HasSize, HasStyle {

  private static final long serialVersionUID = 1L;

  private final TextField textField = new TextField();
  private final TextField backgroundField = new TextField();
  private final Input textPicker = new Input();
  private final Input backgroundPicker = new Input();
  private final Paragraph largeSample = new Paragraph();
  private final Paragraph normalSample = new Paragraph();
  private final Div preview = new Div(largeSample, normalSample);
  private final Span ratio = new Span();
  private final Span normal = new Span();
  private final Span large = new Span();

  private ContrastCheckerI18n i18n = new ContrastCheckerI18n();
  private String textColor;
  private String backgroundColor;
  private boolean updating;

  /** Creates a checker with black text on a white background. */
  public ContrastChecker() {
    this("#000000", "#ffffff");
  }

  /**
   * Creates a checker with a pair of colors.
   *
   * @param textColor such as {@code #1d4ed8} or {@code fff}
   * @param backgroundColor in the same form
   * @throws IllegalArgumentException when one of them is not a color
   */
  public ContrastChecker(String textColor, String backgroundColor) {
    this.textColor = Color.hex(textColor).toString();
    this.backgroundColor = Color.hex(backgroundColor).toString();
    prepare(textField, textPicker);
    prepare(backgroundField, backgroundPicker);
    layOut();
    applyTexts();
    showColors();
    showResult();
  }

  /**
   * Returns the text color.
   *
   * @return the last valid color in the form {@code #1d4ed8}
   */
  public String getTextColor() {
    return textColor;
  }

  /**
   * Sets the text color.
   *
   * @param color such as {@code #1d4ed8} or {@code fff}
   * @throws IllegalArgumentException when it is not a color
   */
  public void setTextColor(String color) {
    setColor(textField, Color.hex(color), false);
  }

  /**
   * Returns the background color.
   *
   * @return the last valid color in the form {@code #1d4ed8}
   */
  public String getBackgroundColor() {
    return backgroundColor;
  }

  /**
   * Sets the background color.
   *
   * @param color such as {@code #1d4ed8} or {@code fff}
   * @throws IllegalArgumentException when it is not a color
   */
  public void setBackgroundColor(String color) {
    setColor(backgroundField, Color.hex(color), false);
  }

  /**
   * Returns the contrast of the current pair.
   *
   * @return the contrast, or empty while a field holds something that is not a color
   */
  public Optional<Contrast> getContrast() {
    if (textField.isInvalid() || backgroundField.isInvalid()) {
      return Optional.empty();
    }
    return Optional.of(Contrast.between(Color.hex(textColor), Color.hex(backgroundColor)));
  }

  /**
   * Returns the texts.
   *
   * @return the texts in use
   */
  public ContrastCheckerI18n getI18n() {
    return i18n;
  }

  /**
   * Changes the texts, for example to another language.
   *
   * @param i18n the texts
   */
  public void setI18n(ContrastCheckerI18n i18n) {
    this.i18n = Objects.requireNonNull(i18n);
    applyTexts();
    showResult();
  }

  /**
   * Adds a listener that is called when one of the colors changes.
   *
   * @param listener the listener
   * @return a handle that removes the listener
   */
  public Registration addColorChangeListener(ComponentEventListener<ColorChangeEvent> listener) {
    return addListener(ColorChangeEvent.class, listener);
  }

  private void prepare(TextField field, Input picker) {
    picker.setType("color");
    picker.getStyle()
        .set("width", "1.75em")
        .set("height", "1.75em")
        .set("padding", "0")
        .set("border", "0")
        .set("background", "none")
        .set("cursor", "pointer");
    field.setPrefixComponent(picker);
    field.setMaxLength(32);
    field.setAutocapitalize(Autocapitalize.NONE);
    field.getElement().setAttribute("autocomplete", "off");
    field.getElement().setAttribute("spellcheck", "false");
    // The component validates by itself, so the field must not reset the result.
    field.setManualValidation(true);
    field.addValueChangeListener(event -> read(field, event.getValue(), event.isFromClient()));
    picker.addValueChangeListener(event -> read(field, event.getValue(), event.isFromClient()));
  }

  private void layOut() {
    Div fields = new Div(textField, backgroundField);
    fields.getStyle().set("display", "flex").set("flex-wrap", "wrap").set("gap", "1rem");
    for (TextField field : new TextField[] {textField, backgroundField}) {
      field.getStyle().set("flex", "1 1 12rem").set("min-width", "0");
    }

    largeSample.getStyle().set("font-size", "24px").set("line-height", "1.3").set("margin", "0");
    normalSample
        .getStyle()
        .set("font-size", "16px")
        .set("line-height", "1.5")
        .set("margin", "0.5rem 0 0");
    preview
        .getStyle()
        .set("padding", "1rem")
        .set("border", "1px solid rgba(128, 128, 128, 0.5)")
        .set("border-radius", "0.5rem")
        .set("overflow-wrap", "anywhere");

    ratio.getStyle().set("font-weight", "700");
    Div result = new Div(ratio, normal, large);
    result.getElement().setAttribute("role", "status");
    result.getStyle().set("display", "flex").set("flex-wrap", "wrap").set("gap", "0.5rem 1.5rem");

    Div content = getContent();
    content.addClassName("arteontools-contrast-checker");
    content.getStyle().set("display", "flex").set("flex-direction", "column").set("gap", "1rem");
    content.add(fields, preview, result);
  }

  private void applyTexts() {
    textField.setLabel(i18n.getTextColor());
    backgroundField.setLabel(i18n.getBackgroundColor());
    textField.setErrorMessage(i18n.getInvalidColor());
    backgroundField.setErrorMessage(i18n.getInvalidColor());
    textPicker.getElement().setAttribute("aria-label", pickerName(i18n.getTextColor()));
    backgroundPicker.getElement().setAttribute("aria-label", pickerName(i18n.getBackgroundColor()));
    largeSample.setText(i18n.getPreview());
    normalSample.setText(i18n.getPreview());
  }

  private String pickerName(String label) {
    return label + ", " + i18n.getColorPicker();
  }

  private void read(TextField field, String value, boolean fromClient) {
    if (updating) {
      return;
    }
    Color color;
    try {
      color = Color.hex(value == null ? "" : value.trim());
    } catch (IllegalArgumentException notAColor) {
      field.setInvalid(true);
      showResult();
      return;
    }
    setColor(field, color, fromClient);
  }

  private void setColor(TextField field, Color color, boolean fromClient) {
    String value = color.toString();
    String previous;
    if (field == textField) {
      previous = textColor;
      textColor = value;
    } else {
      previous = backgroundColor;
      backgroundColor = value;
    }
    field.setInvalid(false);
    showColors();
    showResult();
    if (!value.equals(previous)) {
      fireEvent(new ColorChangeEvent(this, fromClient));
    }
  }

  private void showColors() {
    updating = true;
    try {
      if (!textField.isInvalid()) {
        textField.setValue(textColor);
      }
      if (!backgroundField.isInvalid()) {
        backgroundField.setValue(backgroundColor);
      }
      textPicker.setValue(textColor);
      backgroundPicker.setValue(backgroundColor);
    } finally {
      updating = false;
    }
    preview
        .getStyle()
        .set("color", textColor)
        .set("background-color", backgroundColor);
  }

  private void showResult() {
    Optional<Contrast> contrast = getContrast();
    ratio.setText(i18n.getContrast() + ": " + contrast.map(Contrast::toString).orElse("-"));
    normal.setText(
        i18n.getNormalText() + ": " + contrast.map(Contrast::normalText).map(this::name).orElse("-"));
    large.setText(
        i18n.getLargeText() + ": " + contrast.map(Contrast::largeText).map(this::name).orElse("-"));
  }

  private String name(Contrast.Level level) {
    return level == Contrast.Level.FAIL ? i18n.getFail() : level.name();
  }

  /** Fired when the user or the application changes one of the colors. */
  public static class ColorChangeEvent extends ComponentEvent<ContrastChecker> {

    private static final long serialVersionUID = 1L;

    /**
     * Creates the event.
     *
     * @param source the checker
     * @param fromClient whether the change comes from the browser
     */
    public ColorChangeEvent(ContrastChecker source, boolean fromClient) {
      super(source, fromClient);
    }

    /**
     * Returns the text color.
     *
     * @return the color in the form {@code #1d4ed8}
     */
    public String getTextColor() {
      return getSource().getTextColor();
    }

    /**
     * Returns the background color.
     *
     * @return the color in the form {@code #1d4ed8}
     */
    public String getBackgroundColor() {
      return getSource().getBackgroundColor();
    }

    /**
     * Returns the contrast of the pair.
     *
     * @return the contrast, or empty while the other field holds something that is not a color
     */
    public Optional<Contrast> getContrast() {
      return getSource().getContrast();
    }
  }
}
