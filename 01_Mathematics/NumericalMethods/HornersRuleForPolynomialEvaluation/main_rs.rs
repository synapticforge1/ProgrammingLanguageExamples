---
[dependencies]
---
// Rosetta Code: Horner's rule for polynomial evaluation - https://rosettacode.org/wiki/Horner's_rule_for_polynomial_evaluation
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn horner(coeffs: &[f64], x: f64) -> f64 {
    let mut acc = 0.0;
    // Iterate from the end of the slice to the beginning
    for &c in coeffs.iter().rev() {
        acc = acc * x + c;
    }
    acc
}

fn main() {
    let coeffs = vec![-19.0, 7.0, -4.0, 6.0];
    let x = 3.0;

    let result = horner(&coeffs, x);
    println!("{}", result);
}
