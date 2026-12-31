---
[dependencies]
---
// Rosetta Code: Sum of a series - https://rosettacode.org/wiki/Sum_of_a_series
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn invsqr(n: f64) -> f64 {
    1.0 / (n * n)
}

fn main() {
    let start: i32 = 1;
    let end: i32 = 1000;
    let mut sum: f64 = 0.0;

    for i in start..=end {
        // We cast the integer 'i' to f64 to perform the calculation
        sum += invsqr(i as f64);
    }

    // {:.14} formats the number to 14 decimal places
    println!("{:.14}", sum);
}
