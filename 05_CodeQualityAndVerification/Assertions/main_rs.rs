---
[dependencies]
---
// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

fn main() {
    let x: i32 = 42;
    assert!(x == 42, "Assertion failed: x == 42");
    println!("Assertion passed: the value is 42");
    // assert!(x == 5, "Assertion failed: x == 5");  -> panics and stops the program
}
