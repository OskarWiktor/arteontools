# colorcontrast

A Rust crate that computes the WCAG contrast ratio of a text color and a background color, checks it against level AA and
AAA, and finds the closest shade of a color that passes. It has no dependencies.

```toml
[dependencies]
colorcontrast = "1"
```

```rust
use colorcontrast::{Rgb, TextSize};

let text: Rgb = "#767676".parse()?;
let contrast = text.contrast(Rgb::WHITE);

println!("{contrast}");                                 // 4.54:1
println!("{}", contrast.passes_aa(TextSize::Normal));   // true
println!("{}", contrast.passes_aaa(TextSize::Normal));  // false

let orange: Rgb = "#f28c28".parse()?;
let readable = orange.closest_readable(Rgb::WHITE, 4.5); // the first darker or lighter shade that passes
```

The example program checks one pair from the command line:

```
cargo run --example check -- "#f28c28" "#ffffff"
```

Colors are opaque and written as `#rgb` or `#rrggbb`. The printed ratio is rounded down, so 4.499 never shows as 4.50.

To check a pair without code, use the
[ArteonTools color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker).

Written with AI assistance. MIT license.
