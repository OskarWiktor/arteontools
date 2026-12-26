# designcalc for Processing

The Java library [designcalc](../java) packaged for Processing 4. It checks the WCAG contrast of two colors, converts print sizes to pixels at any DPI and turns pixels into rem.

After installation from the Contribution Manager, open File, Examples, Contributed Libraries, designcalc and run ContrastCheck. It paints five backgrounds with black or white text, whichever reads better, and prints the contrast of each pair.

```processing
import com.arteontools.designcalc.*;

Contrast c = Contrast.between(Color.hex("#ffffff"), Color.hex("#1d4ed8"));
println(c + " " + c.normalText());   // 6.70:1 AA
```

The same calculations with a live preview are in the [color contrast checker on ArteonTools](https://arteontools.com/colours/palettes-contrast/color-contrast-checker).

`designcalc.txt` and `designcalc.zip` in this folder are the files that the Processing Contribution Manager reads.
