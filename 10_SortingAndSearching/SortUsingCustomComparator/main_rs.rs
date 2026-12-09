// Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
    let mut words = ["Here", "are", "some", "sample", "strings", "to", "be", "sorted"];
    // descending length, then ascending case-insensitive
    words.sort_by(|l, r| {
        r.len().cmp(&l.len()).then_with(|| l.to_lowercase().cmp(&r.to_lowercase()))
    });
    println!("{}", words.join(" "));
}
