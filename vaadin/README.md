# Contrast Checker for Vaadin

A Vaadin Flow component with two color fields, a preview and the contrast ratio of the pair according to WCAG 2. It shows whether the pair meets level AA or AAA for normal and for large text.

![Two color fields, a preview and the result 6.70:1, AA for normal text and AAA for large text](docs/screenshot-vaadin-25.png)

- The user types a color such as `#1d4ed8` or `fff`, or uses the color picker of the browser.
- A value that is not a color shows an error message. The text stays in the field, so it can be corrected.
- The component runs on the server and adds no JavaScript package to the frontend build.
- All texts can be translated.

## Install

```xml
<dependency>
  <groupId>com.arteontools</groupId>
  <artifactId>vaadin-contrast-checker</artifactId>
  <version>1.0.0</version>
</dependency>
```

The component needs Java 17 and Vaadin 24.5 or newer. It was tested in a browser with Vaadin 24.5.0 and 25.4.1.

## Use

```java
ContrastChecker checker = new ContrastChecker("#1d4ed8", "#ffffff");
checker.addColorChangeListener(event ->
    event.getContrast().ifPresent(contrast ->
        Notification.show(contrast + " " + contrast.normalText())));
add(checker);
```

`getContrast()` is empty while one of the fields holds something that is not a color. `getTextColor()` and `getBackgroundColor()` then return the last valid colors.

## Translate

```java
checker.setI18n(new ContrastCheckerI18n()
    .setTextColor("Textfarbe")
    .setBackgroundColor("Hintergrundfarbe")
    .setColorPicker("Farbauswahl")
    .setInvalidColor("Schreibe die Farbe wie #1d4ed8 oder fff.")
    .setContrast("Kontrast")
    .setNormalText("Normaler Text")
    .setLargeText("Großer Text")
    .setFail("Nicht bestanden")
    .setPreview("Zwölf Boxkämpfer jagen Viktor quer über den großen Sylter Deich."));
```

## Links

- [ArteonTools](https://arteontools.com), free tools that run in the browser
- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker) for a quick check without code
- [designcalc](../java), the Java library behind this component

The code and the documentation were written with the help of an AI assistant and tested as described above.

License: MIT
