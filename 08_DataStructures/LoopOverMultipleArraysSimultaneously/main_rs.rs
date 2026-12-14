---
[dependencies]
---
// Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    let input = vec!["abc", "ABC", "123"];

    let result: String = (0..input.len())
        .map(|i| {
            input
                .iter()
                .filter_map(|s| s.chars().nth(i))
                .collect::<String>()
        })
        .collect::<Vec<String>>()
        .join("\n");

    println!("{}", result);
}
