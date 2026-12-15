---
[dependencies]
---
// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D48): prints the byte and character lengths of three strings (was: the byte length of "Hello, World!" only).
fn main() {
    // In Rust, strings are UTF-8 by default.
    // .as_bytes() provides a view of the underlying byte array; .chars() iterates code points.
    for s in ["Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"] {
        let bytes = s.as_bytes();
        println!("{}: {} bytes, {} characters", s, bytes.len(), s.chars().count());
    }
    // Output: 13/13, 7/5, 28/7
}
