# designcalc for Java

A small library without dependencies for WCAG color contrast, print sizes in pixels and rem units. It needs Java 11 or newer.

```java
import com.arteontools.designcalc.*;

Contrast contrast = Contrast.between(Color.hex("#ffffff"), Color.hex("#1d4ed8"));
contrast.toString();                          // 6.70:1
contrast.normalText();                        // AA
contrast.largeText();                         // AAA

LengthUnit.MILLIMETER.toPixels(210, 300);     // 2480
LengthUnit.CENTIMETER.fromPixels(3000, 300);  // 25.4

Rem.fromPixels(18);                           // 1.125
```

A wrong value, such as `Color.hex("red")` or a DPI of 0, throws `IllegalArgumentException` with an explanation.

The same calculations with a preview are on [ArteonTools](https://arteontools.com), for example the [color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker).

License: MIT
