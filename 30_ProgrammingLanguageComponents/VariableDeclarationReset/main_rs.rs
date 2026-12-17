---
[dependencies]
---
// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    let s = vec![1, 2, 2, 3, 4, 4, 5];

    let mut prev: Option<i32> = None;

    for i in 0..s.len() {
        let curr = s[i];

        // Check if i > 0 and if current matches previous
        if i > 0 && Some(curr) == prev {
            println!("{}", i);
        }

        prev = Some(curr);
    }
}
