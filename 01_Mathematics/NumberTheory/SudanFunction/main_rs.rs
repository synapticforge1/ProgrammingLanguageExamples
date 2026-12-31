---
[dependencies]
---
// Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the printed line is now "F(1,3,3) =  35" (as main_py.py), not "F(1, 3, 3) = 35".
fn f(n: u64, x: u64, y: u64) -> u64 {
    if n == 0 {
        x + y
    } else if y == 0 {
        x
    } else {
        // In Rust, we call the function recursively just like in TS.
        // Note: This specific function grows extremely fast and
        // may cause a stack overflow for larger inputs.
        f(n - 1, f(n, x, y - 1), f(n, x, y - 1) + y)
    }
}

fn main() {
    let result = f(1, 3, 3);
    println!("F(1,3,3) =  {}", result);
}
