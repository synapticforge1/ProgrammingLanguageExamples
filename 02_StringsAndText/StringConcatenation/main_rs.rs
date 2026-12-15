---
[dependencies]
---
// Rosetta Code: String concatenation - https://rosettacode.org/wiki/String_concatenation
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    let s1 = "hello"; // This is a &str (string slice)
    println!("{} world", s1);

    let s2 = format!("{} world", s1); // format! creates a new String
    println!("{}", s2);
}
