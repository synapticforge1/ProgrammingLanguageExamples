---
[dependencies]
---
// Rosetta Code: Sort a list of object identifiers - https://rosettacode.org/wiki/Sort_a_list_of_object_identifiers
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// main.rs
fn main() {
    let mut data = vec![
        "1.3.6.1.4.1.11.2.17.19.3.4.0.10",
        "1.3.6.1.4.1.11.2.17.5.2.0.79",
        "1.3.6.1.4.1.11.2.17.19.3.4.0.4",
        "1.3.6.1.4.1.11150.3.4.0.1",
        "1.3.6.1.4.1.11.2.17.19.3.4.0.1",
        "1.3.6.1.4.1.11150.3.4.0",
    ];

    data.sort_by(|a, b| {
        let a_parts = a.split('.').filter_map(|s| s.parse::<u64>().ok());
        let b_parts = b.split('.').filter_map(|s| s.parse::<u64>().ok());
        a_parts.cmp(b_parts)
    });

    for s in data {
        println!("{}", s);
    }
}
