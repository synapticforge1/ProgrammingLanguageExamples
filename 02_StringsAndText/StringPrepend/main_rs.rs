---
[dependencies]
---
// Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    let mut s: String = String::from("12345678");

    // By concatenation/insertion
    s.insert(0, '0');

    println!("{}", s);
}
