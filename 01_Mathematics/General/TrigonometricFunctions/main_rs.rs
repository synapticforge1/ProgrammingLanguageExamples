---
[dependencies]
---
use std::f64::consts::PI;

fn radians(degrees: f64) -> f64 {
    degrees * (PI / 180.0)
}

fn degrees(radians: f64) -> f64 {
    radians * (180.0 / PI)
}

fn main() {
    let rad: f64 = PI / 4.0;
    let deg: f64 = 45.0;

    // Standard Trig functions
    println!("Sine: {} {}", rad.sin(), radians(deg).sin());
    println!("Cosine: {} {}", rad.cos(), radians(deg).cos());
    println!("Tangent: {} {}", rad.tan(), radians(deg).tan());

    // Inverse Trig functions
    let arcsine: f64 = rad.sin().asin();
    println!("Arcsine: {} {}", arcsine, degrees(arcsine));

    let arccosine: f64 = rad.cos().acos();
    println!("Arccosine: {} {}", arccosine, degrees(arccosine));

    let arctangent: f64 = rad.tan().atan();
    println!("Arctangent: {} {}", arctangent, degrees(arctangent));
}
