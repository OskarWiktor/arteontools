//! `cargo run --example check -- "#f28c28" "#ffffff"`

use colorcontrast::{Rgb, TextSize};

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut args = std::env::args().skip(1);
    let (Some(text), Some(background)) = (args.next(), args.next()) else {
        return Err("usage: check <text color> <background color>".into());
    };
    let (text, background): (Rgb, Rgb) = (text.parse()?, background.parse()?);
    let contrast = text.contrast(background);
    println!("{text} on {background}: {contrast}");
    println!(
        "AA: {}, AAA: {}",
        contrast.passes_aa(TextSize::Normal),
        contrast.passes_aaa(TextSize::Normal)
    );
    if !contrast.passes_aa(TextSize::Normal) {
        if let Some(shade) = text.closest_readable(background, 4.5) {
            println!("Closest shade that passes AA: {shade}");
        }
    }
    Ok(())
}
