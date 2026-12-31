---
[dependencies]
---
// Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): each value is printed rounded to 14 significant digits (g14), because the last digits depend on the platform's math library.
use std::f64::consts::PI;

fn radians(degrees: f64) -> f64 {
    degrees * (PI / 180.0)
}

fn degrees(radians: f64) -> f64 {
    radians * (180.0 / PI)
}

// 14 significant digits: scientific text with 13 digits after the point, read back and printed without a trailing ".0"
fn g14(x: f64) -> String {
    format!("{:.13e}", x).parse::<f64>().unwrap().to_string()
}

fn main() {
    let rad: f64 = PI / 4.0;
    let deg: f64 = 45.0;

    // Standard Trig functions
    println!("Sine: {} {}", g14(rad.sin()), g14(radians(deg).sin()));
    println!("Cosine: {} {}", g14(rad.cos()), g14(radians(deg).cos()));
    println!("Tangent: {} {}", g14(rad.tan()), g14(radians(deg).tan()));

    // Inverse Trig functions
    let arcsine: f64 = rad.sin().asin();
    println!("Arcsine: {} {}", g14(arcsine), g14(degrees(arcsine)));

    let arccosine: f64 = rad.cos().acos();
    println!("Arccosine: {} {}", g14(arccosine), g14(degrees(arccosine)));

    let arctangent: f64 = rad.tan().atan();
    println!("Arctangent: {} {}", g14(arctangent), g14(degrees(arctangent)));
}
