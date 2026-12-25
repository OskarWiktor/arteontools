use std::io::{self, Write};
use std::process::ExitCode;

use designcalc::{
    contrast, format_contrast, format_number, parse_color, parse_positive, print_pixels, unit_in_mm,
};

const HELP: &str = "\
Color contrast, print sizes in pixels and rem units

Usage:
  designcalc contrast TEXT BACKGROUND       contrast of two colors according to WCAG
  designcalc pixels WIDTH HEIGHT UNIT DPI   pixels for a print, UNIT is mm, cm, in or pt
  designcalc size WIDTH HEIGHT DPI          print size of an image given in pixels
  designcalc rem PIXELS [BASE]              pixels to rem, BASE is 16 if you leave it out

Examples:
  designcalc contrast \"#ffffff\" \"#1d4ed8\"
  designcalc pixels 21 29.7 cm 300

More tools: https://arteontools.com";

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let args: Vec<&str> = args.iter().map(String::as_str).collect();
    match run(&args) {
        Ok(text) => {
            // A closed pipe, as in `designcalc | head -1`, is not an error.
            let _ = writeln!(io::stdout(), "{text}");
            ExitCode::SUCCESS
        }
        Err(message) => {
            eprintln!("{message}");
            ExitCode::from(2)
        }
    }
}

fn run(args: &[&str]) -> Result<String, String> {
    match args {
        [] | ["help" | "--help" | "-h"] => Ok(HELP.to_string()),
        ["--version" | "-V"] => Ok(format!("designcalc {}", env!("CARGO_PKG_VERSION"))),
        ["contrast", text, background] => describe_contrast(text, background),
        ["pixels", width, height, unit, dpi] => describe_pixels(width, height, unit, dpi),
        ["size", width, height, dpi] => describe_size(width, height, dpi),
        ["rem", pixels] => describe_rem(pixels, "16"),
        ["rem", pixels, base] => describe_rem(pixels, base),
        [command, ..] => Err(format!(
            "Wrong command or number of values: {command}\nRun: designcalc help"
        )),
    }
}

fn describe_contrast(text: &str, background: &str) -> Result<String, String> {
    let value = contrast(parse_color(text)?, parse_color(background)?);
    let level = |aa: f64, aaa: f64| match value {
        v if v >= aaa => "AAA",
        v if v >= aa => "AA",
        _ => "too low",
    };
    Ok(format!(
        "{}\nNormal text: {}\nLarge text: {}",
        format_contrast(value),
        level(4.5, 7.0),
        level(3.0, 4.5)
    ))
}

fn describe_pixels(width: &str, height: &str, unit: &str, dpi: &str) -> Result<String, String> {
    let factor = unit_in_mm(unit)?;
    let dpi = parse_positive(dpi)?;
    let width = print_pixels(parse_positive(width)? * factor, dpi);
    let height = print_pixels(parse_positive(height)? * factor, dpi);
    if width < 1.0 || height < 1.0 {
        return Err("This print is smaller than one pixel.".to_string());
    }
    Ok(format!("{width} x {height} px"))
}

fn describe_size(width: &str, height: &str, dpi: &str) -> Result<String, String> {
    let dpi = parse_positive(dpi)?;
    let width = parse_positive(width)? / dpi;
    let height = parse_positive(height)? / dpi;
    Ok(format!(
        "{:.2} x {:.2} cm\n{:.2} x {:.2} in",
        width * 2.54,
        height * 2.54,
        width,
        height
    ))
}

fn describe_rem(pixels: &str, base: &str) -> Result<String, String> {
    Ok(format!(
        "{} rem",
        format_number(parse_positive(pixels)? / parse_positive(base)?)
    ))
}
