package com.arteontools.vaadin;

import java.io.Serializable;
import java.util.Objects;

/** Texts shown by {@link ContrastChecker}. The defaults are English. */
public class ContrastCheckerI18n implements Serializable {

  private static final long serialVersionUID = 1L;

  private String textColor = "Text color";
  private String backgroundColor = "Background color";
  private String colorPicker = "Color picker";
  private String invalidColor = "Write the color like #1d4ed8 or fff.";
  private String contrast = "Contrast";
  private String normalText = "Normal text";
  private String largeText = "Large text";
  private String fail = "Fail";
  private String preview = "The quick brown fox jumps over the lazy dog.";

  /** Creates the English texts. */
  public ContrastCheckerI18n() {
    // The fields hold the defaults.
  }

  /**
   * Returns the label of the first field.
   *
   * @return the label
   */
  public String getTextColor() {
    return textColor;
  }

  /**
   * Sets the label of the first field.
   *
   * @param textColor the label
   * @return this object
   */
  public ContrastCheckerI18n setTextColor(String textColor) {
    this.textColor = Objects.requireNonNull(textColor);
    return this;
  }

  /**
   * Returns the label of the second field.
   *
   * @return the label
   */
  public String getBackgroundColor() {
    return backgroundColor;
  }

  /**
   * Sets the label of the second field.
   *
   * @param backgroundColor the label
   * @return this object
   */
  public ContrastCheckerI18n setBackgroundColor(String backgroundColor) {
    this.backgroundColor = Objects.requireNonNull(backgroundColor);
    return this;
  }

  /**
   * Returns the name of the color picker for screen readers. The label of the field precedes it.
   *
   * @return the name
   */
  public String getColorPicker() {
    return colorPicker;
  }

  /**
   * Sets the name of the color picker for screen readers.
   *
   * @param colorPicker the name
   * @return this object
   */
  public ContrastCheckerI18n setColorPicker(String colorPicker) {
    this.colorPicker = Objects.requireNonNull(colorPicker);
    return this;
  }

  /**
   * Returns the message for a value that is not a color.
   *
   * @return the message
   */
  public String getInvalidColor() {
    return invalidColor;
  }

  /**
   * Sets the message for a value that is not a color.
   *
   * @param invalidColor the message
   * @return this object
   */
  public ContrastCheckerI18n setInvalidColor(String invalidColor) {
    this.invalidColor = Objects.requireNonNull(invalidColor);
    return this;
  }

  /**
   * Returns the name of the ratio.
   *
   * @return the name
   */
  public String getContrast() {
    return contrast;
  }

  /**
   * Sets the name of the ratio.
   *
   * @param contrast the name
   * @return this object
   */
  public ContrastCheckerI18n setContrast(String contrast) {
    this.contrast = Objects.requireNonNull(contrast);
    return this;
  }

  /**
   * Returns the name of the result for normal text.
   *
   * @return the name
   */
  public String getNormalText() {
    return normalText;
  }

  /**
   * Sets the name of the result for normal text.
   *
   * @param normalText the name
   * @return this object
   */
  public ContrastCheckerI18n setNormalText(String normalText) {
    this.normalText = Objects.requireNonNull(normalText);
    return this;
  }

  /**
   * Returns the name of the result for large text.
   *
   * @return the name
   */
  public String getLargeText() {
    return largeText;
  }

  /**
   * Sets the name of the result for large text.
   *
   * @param largeText the name
   * @return this object
   */
  public ContrastCheckerI18n setLargeText(String largeText) {
    this.largeText = Objects.requireNonNull(largeText);
    return this;
  }

  /**
   * Returns the word shown when the contrast is too low.
   *
   * @return the word
   */
  public String getFail() {
    return fail;
  }

  /**
   * Sets the word shown when the contrast is too low.
   *
   * @param fail the word
   * @return this object
   */
  public ContrastCheckerI18n setFail(String fail) {
    this.fail = Objects.requireNonNull(fail);
    return this;
  }

  /**
   * Returns the sample sentence.
   *
   * @return the sentence
   */
  public String getPreview() {
    return preview;
  }

  /**
   * Sets the sample sentence.
   *
   * @param preview the sentence
   * @return this object
   */
  public ContrastCheckerI18n setPreview(String preview) {
    this.preview = Objects.requireNonNull(preview);
    return this;
  }
}
