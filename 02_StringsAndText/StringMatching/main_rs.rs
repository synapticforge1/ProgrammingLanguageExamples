---
[dependencies]
---
// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: booleans print as True/False to match the shared output.
// main.rs
fn main() {
    let s1 = "abracadabra";
    let s2 = "abra";

    println!("{} begins with {}: {}", s1, s2, if s1.starts_with(s2) { "True" } else { "False" });
    println!("{} ends with {}: {}", s1, s2, if s1.ends_with(s2) { "True" } else { "False" });

    if s1.contains(s2) {
        // match_indices returns an iterator of (index, matched_str)
        let indices: Vec<String> = s1.match_indices(s2).map(|(i, _)| i.to_string()).collect();

        print!("{} contains {} at these indices: ", s1, s2);
        println!("{}", indices.join(", "));
    } else {
        println!("{} does not contain {}.", s1, s2);
    }
}
