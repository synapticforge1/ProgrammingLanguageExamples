---
[dependencies]
---
// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// main.rs
fn main() {
    let haystack = vec![
        "Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo",
    ];
    let needles = vec!["Washington", "Bush"];

    for needle in needles {
        // Find the index of the first occurrence
        let position = haystack.iter().position(|&x| x == needle);

        match position {
            None => println!("{} is not in haystack", needle),
            Some(index) => println!("{} {}", index, needle),
        }
    }
}
