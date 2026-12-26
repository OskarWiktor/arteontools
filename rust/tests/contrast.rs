//! Behaviour checks for the public API.

use colorcontrast::{Rgb, TextSize};

fn color(text: &str) -> Rgb {
    text.parse().unwrap()
}

#[test]
fn known_ratios() {
    for (text, background, expected) in [
        ("#000000", "#ffffff", 21.0),
        ("#ffffff", "#ffffff", 1.0),
        ("#0000ff", "#ffffff", 8.592),
        ("#ff0000", "#ffffff", 3.998),
        ("#767676", "#ffffff", 4.542),
        ("#777777", "#ffffff", 4.478),
        ("#ffff00", "#000000", 19.556),
    ] {
        let ratio = color(text).contrast(color(background)).ratio();
        assert!(
            (ratio - expected).abs() < 0.001,
            "{text} on {background}: {ratio}"
        );
        assert_eq!(ratio, color(background).contrast(color(text)).ratio());
    }
}

#[test]
fn levels() {
    let gray = color("#767676").contrast(Rgb::WHITE);
    assert!(gray.passes_aa(TextSize::Normal) && gray.passes_aaa(TextSize::Large));
    assert!(!gray.passes_aaa(TextSize::Normal));
    let red = color("#f00").contrast(Rgb::WHITE);
    assert!(red.passes_aa(TextSize::Large) && !red.passes_aa(TextSize::Normal));
}

#[test]
fn accepted_notations() {
    for text in ["#abc", "abc", "#AABBCC", "aabbcc", "  #aAbBcC\n"] {
        assert_eq!(color(text), Rgb::new(170, 187, 204), "{text}");
    }
    assert_eq!(color("#1d3557").to_string(), "#1d3557");
}

#[test]
fn rejected_notations() {
    for text in [
        "", "#", "red", "#12", "#1234", "#12345", "#1234567", "##123", "+12", "#+12345", "#ąść",
        "🎨", "12 34 56",
    ] {
        assert!(text.parse::<Rgb>().is_err(), "{text}");
    }
}

#[test]
fn display_never_rounds_a_failing_ratio_up() {
    assert_eq!(Rgb::BLACK.contrast(Rgb::WHITE).to_string(), "21.00:1");
    for value in 0..=255 {
        let contrast = Rgb::new(value, value, value).contrast(Rgb::WHITE);
        let shown: f64 = contrast.to_string().trim_end_matches(":1").parse().unwrap();
        assert!(shown <= contrast.ratio() + 1e-6);
    }
}

#[test]
fn closest_readable_shade() {
    let orange = color("#f28c28");
    let shade = orange.closest_readable(Rgb::WHITE, 4.5).unwrap();
    assert!(shade.contrast(Rgb::WHITE).passes_aa(TextSize::Normal));
    assert!(shade.r > shade.g && shade.g > shade.b);
    assert_eq!(
        Rgb::BLACK.closest_readable(Rgb::WHITE, 4.5),
        Some(Rgb::BLACK)
    );
    assert_eq!(
        Rgb::WHITE.closest_readable(Rgb::WHITE, 21.0),
        Some(Rgb::BLACK)
    );
    assert_eq!(orange.closest_readable(color("#777"), 7.0), None);
    assert_eq!(orange.closest_readable(Rgb::WHITE, f64::NAN), None);
}

#[test]
fn black_or_white_always_reaches_aa() {
    for r in (0..=255).step_by(15) {
        for g in (0..=255).step_by(15) {
            for b in (0..=255).step_by(15) {
                let background = Rgb::new(r, g, b);
                let text = background.readable_black_or_white();
                assert!(
                    text.contrast(background).passes_aa(TextSize::Normal),
                    "{background}"
                );
            }
        }
    }
}
