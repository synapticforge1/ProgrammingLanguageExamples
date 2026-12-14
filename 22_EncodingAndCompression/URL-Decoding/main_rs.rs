---
[dependencies]
urlencoding = "2.1.3"
---

// Rosetta Code: URL decoding - https://rosettacode.org/wiki/URL_decoding
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D33): loops over the task's three test strings (one output line each).

use urlencoding::decode;

fn main() {
    for encoded in ["http%3A%2F%2Ffoo%20bar%2F", "google.com/search?q=%60Abdu%27l-Bah%C3%A1", "%25%32%35"] {
        // The decode function returns a Result (in case of invalid UTF-8)
        // .expect() handles the potential error by panicking with a message
        let decoded = decode(encoded).expect("UTF-8");

        println!("{}", decoded);
    }
}
