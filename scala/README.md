# designcalc for Scala

A small library without dependencies for WCAG color contrast, print sizes in pixels and rem units. It works with Scala 3 and Scala 2.13 on Java 11 or newer.

```scala
// build.sbt
libraryDependencies += "com.arteontools" %% "designcalc-scala" % "1.0.0"
```

```scala
import com.arteontools.designcalc.scaladsl._

Color.fromHex("#1d4ed8")                             // Some(Color(29,78,216))
Color.fromHex("blue")                                // None

val contrast = Contrast(Color(255, 255, 255), Color(29, 78, 216))
contrast.label                                       // 6.70:1
contrast.normalText                                  // AA
contrast.largeText                                   // AAA

LengthUnit.Millimeter.toPixels(210, dpi = 300)       // 2480
LengthUnit.Centimeter.fromPixels(3000, dpi = 300)    // 25.4

Rem.fromPixels(18)                                   // 1.125
```

A wrong number, such as a DPI of 0 or a color channel of 256, throws `IllegalArgumentException` with an explanation.

The same calculations with a preview are on [ArteonTools](https://arteontools.com), for example the [color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker).

To build it, run `gradle build` for Scala 3 or `gradle build -PscalaBinary=2.13` for Scala 2.13.

License: MIT
