---
[dependencies]
---

// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn strip_chars(s: &str, r: &str) -> String {
    s.chars().filter(|c| !r.contains(*c)).collect()
}

fn main() {
    let input = "She was a soul stripper. She took my heart!";
    let to_remove = "aei";

    let result = strip_chars(input, to_remove);
    println!("{}", result);
    // Output: Sh ws  soul strppr. Sh took my hrt!
}
