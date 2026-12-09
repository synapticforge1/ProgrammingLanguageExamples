---
[dependencies]
---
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
