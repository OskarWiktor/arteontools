# DesignCalc for Swift

A small Swift library for people who prepare graphics and websites. It checks the WCAG contrast of two colors, converts print sizes to pixels at a given DPI and back, and turns pixels into rem. It has no dependencies and works on macOS, iOS, Linux and Windows.

```swift
dependencies: [
    .package(url: "https://github.com/OskarWiktor/arteontools.git", from: "1.0.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [.product(name: "DesignCalc", package: "arteontools")]),
]
```

```swift
import DesignCalc

let text = RGBColor(hex: "#ffffff")!
let background = RGBColor(hex: "#1d4ed8")!
let ratio = DesignCalc.contrastRatio(text, background)
DesignCalc.formatRatio(ratio)                   // "6.70:1"
DesignCalc.contrastLevels(text, background)     // (normal: .aa, large: .aaa)

try DesignCalc.printPixels(width: 21, height: 29.7, unit: .centimeter, dpi: 300)  // (2480, 3508)
try DesignCalc.printSize(width: 3000, height: 2000, dpi: 300, unit: .inch)        // (10.0, 6.67)
try DesignCalc.pxToRem(18)                                                         // 1.125
```

`RGBColor(hex:)` reads `#1d4ed8`, `1d4ed8` and `fff` and returns nil for anything else. The other functions throw `DesignCalcError` when a number is not above 0 and up to 1,000,000, or when a print is smaller than one pixel. The ratio is cut to two decimals, not rounded, so a pair that fails AA never shows 4.50:1.

The `Package.swift` file is at the root of the repository, because Swift Package Manager reads it from there. The code is in this folder. Run the tests with `swift test` from the root. Tested with Swift 6.0 on Linux.

## Links

The same calculations with more options and a preview are on [ArteonTools](https://arteontools.com):

- [Color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker)
- [Source code](https://github.com/OskarWiktor/arteontools/tree/main/swift)

License: MIT
