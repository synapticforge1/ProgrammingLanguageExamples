---
[dependencies]
---
// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the vectors are printed like main_py.py, as (x, y, z) and with two spaces after each semicolon, instead of the {:?} array form; the numbers stay f64.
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

fn show(v: [f64; 3]) -> String {
    format!("({}, {}, {})", v[0], v[1], v[2])
}

fn main() {
    let a = [3.0, 4.0, 5.0];
    let b = [4.0, 3.0, 5.0];
    let c = [-5.0, -12.0, -13.0];

    println!("a = {};  b = {};  c = {}", show(a), show(b), show(c));
    println!("a . b = {}", dotp(&a, &b));
    println!("a x b = {}", show(crossp(a, b)));
    println!("a . (b x c) = {}", scalartriplep(a, b, c));
    println!("a x (b x c) = {}", show(vectortriplep(a, b, c)));
}
