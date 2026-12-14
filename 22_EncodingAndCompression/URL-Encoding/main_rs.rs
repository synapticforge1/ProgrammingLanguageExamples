---
[dependencies]
percent-encoding = "2.3"
---
// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D33): loops over two test strings (added "Hello, World! ~-._*'()+ é€"); the encoding code is unchanged.
use percent_encoding::{utf8_percent_encode, NON_ALPHANUMERIC};

fn main() {
    for url in ["http://foo bar/", "Hello, World! ~-._*'()+ é€"] {
        // In Python, safe='' means encode everything that isn't alphanumeric.
        // In Rust, we use the NON_ALPHANUMERIC set to achieve the same.
        let encoded = utf8_percent_encode(url, NON_ALPHANUMERIC).to_string();

        println!("{}", encoded);
    }
}
