//! Calculations behind the `designcalc` command.

const MM_PER_INCH: f64 = 25.4;
const MAX_NUMBER: f64 = 1_000_000.0;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Color {
    pub red: u8,
    pub green: u8,
    pub blue: u8,
}

/// Reads `#1d4ed8`, `1D4ED8` and the short form `fff`.
pub fn parse_color(text: &str) -> Result<Color, String> {
    let hex = text.strip_prefix('#').unwrap_or(text);
    let digits: Option<Vec<u8>> = hex
        .chars()
        .map(|c| c.to_digit(16).map(|digit| digit as u8))
        .collect();
    match digits.as_deref() {
        Some([r, g, b]) => Ok(Color {
            red: r * 17,
            green: g * 17,
            blue: b * 17,
        }),
        Some([r1, r2, g1, g2, b1, b2]) => Ok(Color {
            red: r1 * 16 + r2,
            green: g1 * 16 + g2,
            blue: b1 * 16 + b2,
        }),
        _ => Err(format!(
            "\"{text}\" is not a color. Write it like #1d4ed8 or fff."
        )),
    }
}

fn linear(channel: u8) -> f64 {
    let value = f64::from(channel) / 255.0;
    if value <= 0.04045 {
        value / 12.92
    } else {
        ((value + 0.055) / 1.055).powf(2.4)
    }
}

fn luminance(color: Color) -> f64 {
    0.2126 * linear(color.red) + 0.7152 * linear(color.green) + 0.0722 * linear(color.blue)
}

/// WCAG contrast from 1 to 21.
pub fn contrast(first: Color, second: Color) -> f64 {
    let (a, b) = (luminance(first) + 0.05, luminance(second) + 0.05);
    a.max(b) / a.min(b)
}

/// Cuts to two decimals, because rounding up could show 4.50 for a failing pair.
pub fn format_contrast(value: f64) -> String {
    format!("{:.2}:1", (value * 100.0 + 0.0001).floor() / 100.0)
}

/// Reads a number above zero and up to a million. A comma works as a decimal separator too.
pub fn parse_positive(text: &str) -> Result<f64, String> {
    text.replacen(',', ".", 1)
        .parse()
        .ok()
        .filter(|value: &f64| *value > 0.0 && *value <= MAX_NUMBER)
        .ok_or_else(|| format!("\"{text}\" is not a number above 0 and up to 1000000."))
}

/// Returns the length of one unit in millimeters.
pub fn unit_in_mm(unit: &str) -> Result<f64, String> {
    match unit.to_ascii_lowercase().as_str() {
        "mm" => Ok(1.0),
        "cm" => Ok(10.0),
        "in" => Ok(MM_PER_INCH),
        "pt" => Ok(MM_PER_INCH / 72.0),
        _ => Err(format!("\"{unit}\" is not a unit. Use mm, cm, in or pt.")),
    }
}

/// Pixels needed to print a length at the resolution.
pub fn print_pixels(length_mm: f64, dpi: f64) -> f64 {
    (length_mm / MM_PER_INCH * dpi).round()
}

/// Shortens a number to at most four decimals.
pub fn format_number(value: f64) -> String {
    let text = format!("{value:.4}");
    text.trim_end_matches('0').trim_end_matches('.').to_string()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn ratio(first: &str, second: &str) -> String {
        format_contrast(contrast(
            parse_color(first).unwrap(),
            parse_color(second).unwrap(),
        ))
    }

    #[test]
    fn known_contrasts() {
        assert_eq!(ratio("000", "fff"), "21.00:1");
        assert_eq!(ratio("#336699", "369"), "1.00:1");
        assert_eq!(ratio("#767676", "#FFFFFF"), "4.54:1");
        assert_eq!(ratio("#777", "#fff"), "4.47:1");
        assert_eq!(ratio("fff", "1d4ed8"), "6.70:1");
    }

    #[test]
    fn wrong_colors() {
        for text in [
            "", "#", "red", "#12", "#12345", "1234567", "##fff", "żół", "#ffg", "-12",
        ] {
            assert!(parse_color(text).is_err(), "{text}");
        }
    }

    #[test]
    fn paper_in_pixels() {
        assert_eq!(print_pixels(210.0, 300.0), 2480.0);
        assert_eq!(print_pixels(297.0, 300.0), 3508.0);
        assert_eq!(print_pixels(8.5 * unit_in_mm("in").unwrap(), 300.0), 2550.0);
        assert_eq!(print_pixels(72.0 * unit_in_mm("PT").unwrap(), 96.0), 96.0);
    }

    #[test]
    fn numbers() {
        assert_eq!(parse_positive("21,5"), Ok(21.5));
        assert_eq!(parse_positive(".5"), Ok(0.5));
        for text in [
            "", "0", "-3", "abc", "1,2,3", "1.000,5", "NaN", "inf", "1000001",
        ] {
            assert!(parse_positive(text).is_err(), "{text}");
        }
        assert_eq!(format_number(1.125), "1.125");
        assert_eq!(format_number(100.0), "100");
        assert_eq!(format_number(1.0 / 3.0), "0.3333");
    }
}
