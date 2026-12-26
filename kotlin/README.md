# designcalc for Kotlin Multiplatform

A small library without dependencies for WCAG color contrast, print sizes in pixels and rem units. It works on the JVM (Java 11 or newer), in JavaScript, in WebAssembly and on 64-bit Linux.

```kotlin
// build.gradle.kts
kotlin {
    sourceSets {
        commonMain.dependencies { implementation("com.arteontools:designcalc-kotlin:1.0.0") }
    }
}
```

```kotlin
import com.arteontools.designcalc.*

val contrast = Contrast.between(Color.hex("#ffffff"), Color.hex("#1d4ed8"))
contrast.toString()                                // 6.70:1
contrast.normalText                                // AA
contrast.largeText                                 // AAA

LengthUnit.MILLIMETER.toPixels(210.0, dpi = 300.0)      // 2480
LengthUnit.CENTIMETER.fromPixels(3000.0, dpi = 300.0)   // 25.4

Rem.fromPixels(18.0)                               // 1.125
```

A wrong value, such as `Color.hex("red")` or a DPI of 0, throws `IllegalArgumentException` with an explanation.

The same calculations with a preview are on [ArteonTools](https://arteontools.com), for example the [color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker).

License: MIT
