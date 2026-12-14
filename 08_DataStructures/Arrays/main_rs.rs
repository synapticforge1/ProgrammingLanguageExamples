---
[dependencies]
---
// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

fn main() {
    let mut array: Vec<i32> = Vec::new();
    array.push(1);
    array.push(3);
    array[0] = 2;
    println!("{}", array[0]);
}
