---
[dependencies]
---
// Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    // Positive Infinity
    let p = f64::INFINITY;
    println!("{}", !p.is_finite()); // true
    println!("{}", p.is_finite()); // false
    println!("{} {}", p < 0.0, p > 0.0); // false true

    // Negative Infinity
    let n = f64::NEG_INFINITY;
    println!("{}", !n.is_finite()); // true
    println!("{}", n.is_finite()); // false
    println!("{} {}", n < 0.0, n > 0.0); // true false
}
