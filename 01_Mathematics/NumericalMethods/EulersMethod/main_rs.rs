---
[dependencies]
---
// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the temperature prints in 6 columns ({:6.3}, was {:8.3}), so the output follows main_py.py (the standard, D5).
fn newton_cooling(_time: f64, temp: f64) -> f64 {
    -0.07 * (temp - 20.0)
}

fn euler(f: fn(f64, f64) -> f64, y0: f64, a: f64, b: f64, h: f64) {
    let mut t = a;
    let mut y = y0;
    while t <= b + 1e-9 {
        println!("{:6.3} {:6.3}", t, y);
        t += h;
        y += h * f(t, y);
    }
}

fn main() {
    euler(newton_cooling, 100.0, 0.0, 100.0, 10.0);
}
