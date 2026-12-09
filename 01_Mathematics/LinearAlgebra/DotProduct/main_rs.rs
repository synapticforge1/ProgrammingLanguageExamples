---
[dependencies]
---
// src/main.rs
fn dot_product(a: &[f64], b: &[f64]) -> f64 {
    if a.len() != b.len() {
        panic!("Vector sizes must match");
    }

    let mut sum = 0.0;
    for i in 0..a.len() {
        sum += a[i] * b[i];
    }
    sum
}

fn main() {
    let a = [1.0, 3.0, -5.0];
    let b = [4.0, -2.0, -1.0];
    println!("{}", dot_product(&a, &b)); // Output: 18
}