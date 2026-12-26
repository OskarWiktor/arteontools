# Map Contrast Checker for QGIS

A QGIS plugin that checks whether map labels are readable. It adds two tools to the Processing Toolbox, under Map contrast.

- **Check label contrast of a layer** goes through the label styles of a vector layer, rule-based labels included, and compares each text color with its buffer, its background shape or the map background you choose. Opacity is taken into account. The log lists every style with its WCAG contrast and level, and the outputs give the lowest ratio and the number of styles below AA.
- **Contrast between two colors** gives the ratio and the AA or AAA level for any pair of colors.

Text of 18 pt or 14 pt bold counts as large text, which needs 3:1 for AA instead of 4.5:1.

It works with QGIS 3.22 and newer. To install it before it appears in the plugin repository, download [MapContrastChecker-1.0.0.zip](../downloads/MapContrastChecker-1.0.0.zip) and use Plugins, Manage and Install Plugins, Install from ZIP.

The same formula runs in the [color contrast checker on ArteonTools](https://arteontools.com/colours/palettes-contrast/color-contrast-checker).

License: MIT
