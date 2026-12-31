---
[dependencies]
---
// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn ack(m: i32, n: i32) -> i32 {
    if m == 0 {
        n + 1
    } else if n == 0 {
        ack(m - 1, 1)
    } else {
        ack(m - 1, ack(m, n - 1))
    }
}

fn main() {
    for m in 0..5 {
        for n in 0..(5 - m) {
            let result = ack(m, n);
            println!("A({}, {}) = {}", m, n, result);
        }
    }
}