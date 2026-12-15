---
[dependencies]
---
// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn show(s: &str) {
    println!("'{}'", s.replace('\t', "\\t").replace('\r', "\\r").replace('\n', "\\n"));
}

fn main() {
    let s = " \t \r \n String with spaces  \t  \r  \n  ";

    assert_eq!(s.trim(), "String with spaces");
    assert_eq!(s.trim_start(), "String with spaces  \t  \r  \n  ");
    assert_eq!(s.trim_end(), " \t \r \n String with spaces");

    show(s);
    show(s.trim_start());
    show(s.trim_end());
    show(s.trim());
}
