---
[dependencies]
---
// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the task says to detect the error without checking the denominator, so the `y == 0.0` test is replaced by a test of the quotient (infinite or NaN); the quotient prints with {:?} so 0 shows as 0.0, as in main_py.py.
fn div_check(x: f64, y: f64) -> Result<f64, String> {
    let q = x / y;
    if q.is_infinite() || q.is_nan() {
        Err("Attempt to divide by zero".to_string())
    } else {
        Ok(q)
    }
}

fn main() {
    match div_check(0.0, 40.0) {
        Ok(result) => println!("{:?}", result),
        Err(msg) => println!("{}", msg),
    }
    match div_check(40.0, 0.0) {
        Ok(result) => println!("{:?}", result),
        Err(msg) => println!("{}", msg),
    }
}
