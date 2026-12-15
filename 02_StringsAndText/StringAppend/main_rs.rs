---
[dependencies]
---
// Rosetta Code: String append - https://rosettacode.org/wiki/String_append
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    // We use String::from to create a growable string on the heap
    // 'mut' is required because we are modifying the value later
    let mut s: String = String::from("12345678");

    // The push_str method appends a string slice to the existing String
    s.push_str("9!");

    // println! is the Rust macro for console logging
    println!("{}", s);
}
