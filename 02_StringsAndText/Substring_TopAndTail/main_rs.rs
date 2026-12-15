// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
    for word in ["knights", "socks", "brooms"] {
        let s = String::from(word);

        let mut first_removed = s.clone();
        first_removed.remove(0);

        let mut last_removed = s.clone();
        last_removed.pop();

        let mut both_removed = s;
        both_removed.remove(0);
        both_removed.pop();

        println!("['{}', '{}', '{}']", first_removed, last_removed, both_removed);
    }
}
