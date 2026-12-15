---
[dependencies]
---
// Rosetta Code: String interpolation (included) - https://rosettacode.org/wiki/String_interpolation_(included)
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    let original: &str = "Mary had a %s lamb.";
    let extra: &str = "little";

    // Rust's replace takes the pattern to find and the replacement string
    let result = original.replace("%s", extra);

    println!("{}", result);
    // Output: Mary had a little lamb.
}
