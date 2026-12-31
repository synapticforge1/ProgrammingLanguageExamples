---
[dependencies]
---
// Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): the task's twelfth angle 399 is added, and each value is printed the way Python prints round(x, 4) (fmt: the shortest form, a decimal point on whole numbers) instead of {:.4} with trailing zeros.
use std::f64::consts::PI;

fn normalize(mut angle: f64, n: f64) -> f64 {
    while angle <= -n {
        angle += n;
    }
    while angle >= n {
        angle -= n;
    }
    angle
}

fn normalize_deg(angle: f64) -> f64 { normalize(angle, 360.0) }
fn normalize_grad(angle: f64) -> f64 { normalize(angle, 400.0) }
fn normalize_mil(angle: f64) -> f64 { normalize(angle, 6400.0) }
fn normalize_rad(angle: f64) -> f64 { normalize(angle, 2.0 * PI) }

fn deg_to_grad(angle: f64) -> f64 { angle * 10.0 / 9.0 }
fn deg_to_mil(angle: f64) -> f64 { angle * 160.0 / 9.0 }
fn deg_to_rad(angle: f64) -> f64 { angle * PI / 180.0 }
fn grad_to_deg(angle: f64) -> f64 { angle * 9.0 / 10.0 }
fn grad_to_mil(angle: f64) -> f64 { angle * 16.0 }
fn grad_to_rad(angle: f64) -> f64 { angle * PI / 200.0 }
fn mil_to_deg(angle: f64) -> f64 { angle * 9.0 / 160.0 }
fn mil_to_grad(angle: f64) -> f64 { angle / 16.0 }
fn mil_to_rad(angle: f64) -> f64 { angle * PI / 3200.0 }
fn rad_to_deg(angle: f64) -> f64 { angle * 180.0 / PI }
fn rad_to_grad(angle: f64) -> f64 { angle * 200.0 / PI }
fn rad_to_mil(angle: f64) -> f64 { angle * 3200.0 / PI }
fn identity(angle: f64) -> f64 { angle }

// Python's repr(round(x, 4)): {:.4} rounds the exact value half to even, then the trailing zeros go (one digit stays after the point)
fn fmt(x: f64) -> String {
    let s = format!("{:.4}", x);
    let t = s.trim_end_matches('0');
    if t.ends_with('.') { format!("{}0", t) } else { t.to_string() }
}

fn print_angles(angles: &[f64]) {
    let names = ["Degrees", "Gradians", "Mils", "Radians"];
    let normal: [fn(f64) -> f64; 4] = [normalize_deg, normalize_grad, normalize_mil, normalize_rad];
    let convert: [[fn(f64) -> f64; 4]; 4] = [
        [identity, deg_to_grad, deg_to_mil, deg_to_rad],
        [grad_to_deg, identity, grad_to_mil, grad_to_rad],
        [mil_to_deg, mil_to_grad, identity, mil_to_rad],
        [rad_to_deg, rad_to_grad, rad_to_mil, identity],
    ];

    println!(
        "{:<16}{:<16}{:<16}{:<16}{:<16}{:<16}{:<16}",
        "Angle", "Normalized", "Unit", "Degrees", "Gradians", "Mils", "Radians"
    );

    for &angle in angles {
        for i in 0..4 {
            let n_angle = normal[i](angle);
            println!(
                "{:<16}{:<16}{:<16}{:<16}{:<16}{:<16}{:<16}",
                fmt(angle),
                fmt(n_angle),
                names[i],
                fmt(convert[i][0](n_angle)),
                fmt(convert[i][1](n_angle)),
                fmt(convert[i][2](n_angle)),
                fmt(convert[i][3](n_angle))
            );
        }
    }
}

fn main() {
    let angles = vec![-2.0, -1.0, 0.0, 1.0, 2.0, 6.2831853, 16.0, 57.2957795, 359.0, 399.0, 6399.0, 1_000_000.0];
    print_angles(&angles);
}