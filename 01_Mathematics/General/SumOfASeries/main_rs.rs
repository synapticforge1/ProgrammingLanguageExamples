---
[dependencies]
---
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
