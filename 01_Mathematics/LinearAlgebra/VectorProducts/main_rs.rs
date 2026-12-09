---
[dependencies]
---
fn crossp(a: [f64; 3], b: [f64; 3]) -> [f64; 3] {
    // Rust's destructuring makes this very similar to the TS version
    let [a1, a2, a3] = a;
    let [b1, b2, b3] = b;

    [a2 * b3 - a3 * b2, a3 * b1 - a1 * b3, a1 * b2 - a2 * b1]
}

fn dotp(a: &[f64], b: &[f64]) -> f64 {
    if a.len() != b.len() {
        panic!("Vector sizes must match");
    }

    // Using iterators for a clean functional approach
    a.iter().zip(b.iter()).map(|(x, y)| x * y).sum()
}

fn scalartriplep(a: [f64; 3], b: [f64; 3], c: [f64; 3]) -> f64 {
    dotp(&a, &crossp(b, c))
}

fn vectortriplep(a: [f64; 3], b: [f64; 3], c: [f64; 3]) -> [f64; 3] {
    crossp(a, crossp(b, c))
}

fn main() {
    let a = [3.0, 4.0, 5.0];
    let b = [4.0, 3.0, 5.0];
    let c = [-5.0, -12.0, -13.0];

    println!("a = {:?}; b = {:?}; c = {:?}", a, b, c);
    println!("a . b = {}", dotp(&a, &b));
    println!("a x b = {:?}", crossp(a, b));
    println!("a . (b x c) = {}", scalartriplep(a, b, c));
    println!("a x (b x c) = {:?}", vectortriplep(a, b, c));
}
