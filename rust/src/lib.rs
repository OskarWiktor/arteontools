//! WCAG contrast ratio of two colors, with checks for level AA and AAA.
//!
//! ```
//! use colorcontrast::{Rgb, TextSize};
//!
//! let text: Rgb = "#767676".parse()?;
//! let background = Rgb::WHITE;
//!
//! let contrast = text.contrast(background);
//! assert_eq!(format!("{:.2}", contrast.ratio()), "4.54");
//! assert!(contrast.passes_aa(TextSize::Normal));
//! assert!(!contrast.passes_aaa(TextSize::Normal));
//! # Ok::<(), colorcontrast::ParseColorError>(())
//! ```
//!
//! When a pair fails, [`Rgb::closest_readable`] looks for the closest darker or lighter shade that passes:
//!
//! ```
//! use colorcontrast::Rgb;
//!
//! let orange: Rgb = "#f28c28".parse()?;
//! let readable = orange.closest_readable(Rgb::WHITE, 4.5).unwrap();
//! assert!(readable.contrast(Rgb::WHITE).ratio() >= 4.5);
//! # Ok::<(), colorcontrast::ParseColorError>(())
//! ```
//!
//! The crate has no dependencies. The same calculation is available in the browser as the
//! [ArteonTools color contrast checker](https://arteontools.com/colours/palettes-contrast/color-contrast-checker),
//! and the definitions come from [WCAG 2.2](https://www.w3.org/TR/WCAG22/#dfn-contrast-ratio).

use std::fmt;
use std::str::FromStr;

/// An opaque sRGB color with 8 bits per channel.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub struct Rgb {
    /// Red channel.
    pub r: u8,
    /// Green channel.
    pub g: u8,
    /// Blue channel.
    pub b: u8,
}

/// Size of the text that is being checked.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Hash)]
pub enum TextSize {
    /// Text below the large-text limits.
    Normal,
    /// Text of at least 18 points, or at least 14 points when it is bold.
    Large,
}

/// Contrast between two colors.
#[derive(Clone, Copy, Debug, PartialEq, PartialOrd)]
pub struct Contrast(f64);

/// Error returned when a text is not a hexadecimal color.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ParseColorError(String);

impl Rgb {
    /// White, `#ffffff`.
    pub const WHITE: Rgb = Rgb::new(255, 255, 255);
    /// Black, `#000000`.
    pub const BLACK: Rgb = Rgb::new(0, 0, 0);

    /// Creates a color from its channels.
    pub const fn new(r: u8, g: u8, b: u8) -> Self {
        Rgb { r, g, b }
    }

    /// Relative luminance from 0 (black) to 1 (white).
    pub fn relative_luminance(self) -> f64 {
        0.2126 * linear_channel(self.r)
            + 0.7152 * linear_channel(self.g)
            + 0.0722 * linear_channel(self.b)
    }

    /// Contrast with another color. The order of the colors does not matter.
    pub fn contrast(self, other: Rgb) -> Contrast {
        let (first, second) = (self.relative_luminance(), other.relative_luminance());
        Contrast((first.max(second) + 0.05) / (first.min(second) + 0.05))
    }

    /// Black or white, whichever is easier to read on this color.
    pub fn readable_black_or_white(self) -> Rgb {
        if self.contrast(Rgb::BLACK) >= self.contrast(Rgb::WHITE) {
            Rgb::BLACK
        } else {
            Rgb::WHITE
        }
    }

    /// Mixes this color with black and with white in steps of 1/255 and returns the first mix that reaches `ratio`
    /// on `background`. A color that already passes is returned unchanged.
    ///
    /// Returns `None` when neither direction can reach the ratio, for example 7 on a medium gray.
    pub fn closest_readable(self, background: Rgb, ratio: f64) -> Option<Rgb> {
        (0..=255u8)
            .flat_map(|step| [self.mix(Rgb::BLACK, step), self.mix(Rgb::WHITE, step)])
            .find(|shade| shade.contrast(background).ratio() >= ratio)
    }

    fn mix(self, target: Rgb, step: u8) -> Rgb {
        let channel = |from: u8, to: u8| {
            let (from, to, step) = (u32::from(from), u32::from(to), u32::from(step));
            ((from * (255 - step) + to * step + 127) / 255) as u8
        };
        Rgb::new(
            channel(self.r, target.r),
            channel(self.g, target.g),
            channel(self.b, target.b),
        )
    }
}

impl Contrast {
    /// The ratio, from 1 (identical luminance) to 21 (black and white).
    pub fn ratio(self) -> f64 {
        self.0
    }

    /// Level AA: at least 4.5 for normal text and 3 for large text.
    pub fn passes_aa(self, size: TextSize) -> bool {
        self.0 >= if size == TextSize::Large { 3.0 } else { 4.5 }
    }

    /// Level AAA: at least 7 for normal text and 4.5 for large text.
    pub fn passes_aaa(self, size: TextSize) -> bool {
        self.0 >= if size == TextSize::Large { 4.5 } else { 7.0 }
    }
}

impl fmt::Display for Contrast {
    /// Rounds down to two decimals, so a failing 4.499 is never shown as 4.50.
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{:.2}:1", (self.0 * 100.0 + 1e-9).floor() / 100.0)
    }
}

impl fmt::Display for Rgb {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "#{:02x}{:02x}{:02x}", self.r, self.g, self.b)
    }
}

impl FromStr for Rgb {
    type Err = ParseColorError;

    /// Reads `#rgb` and `#rrggbb`. The `#` sign is optional and spaces around the value are ignored.
    fn from_str(text: &str) -> Result<Self, Self::Err> {
        let error = || ParseColorError(text.to_owned());
        let trimmed = text.trim();
        let digits = trimmed.strip_prefix('#').unwrap_or(trimmed);
        if !digits.bytes().all(|byte| byte.is_ascii_hexdigit()) {
            return Err(error());
        }
        let value = u32::from_str_radix(digits, 16).map_err(|_| error())?;
        match digits.len() {
            3 => Ok(Rgb::new(
                ((value >> 8) & 0xf) as u8 * 17,
                ((value >> 4) & 0xf) as u8 * 17,
                (value & 0xf) as u8 * 17,
            )),
            6 => Ok(Rgb::new(
                (value >> 16) as u8,
                (value >> 8) as u8,
                value as u8,
            )),
            _ => Err(error()),
        }
    }
}

impl fmt::Display for ParseColorError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(
            f,
            "expected a color such as #1d3557 or #fff, got {:?}",
            self.0
        )
    }
}

impl std::error::Error for ParseColorError {}

fn linear_channel(value: u8) -> f64 {
    let value = f64::from(value) / 255.0;
    if value <= 0.04045 {
        value / 12.92
    } else {
        ((value + 0.055) / 1.055).powf(2.4)
    }
}
