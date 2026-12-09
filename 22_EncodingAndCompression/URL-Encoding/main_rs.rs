---
[dependencies]
percent-encoding = "2.3"
---
use percent_encoding::{utf8_percent_encode, NON_ALPHANUMERIC};

fn main() {
    let url = "http://foo bar/";

    // In Python, safe='' means encode everything that isn't alphanumeric.
    // In Rust, we use the NON_ALPHANUMERIC set to achieve the same.
    let encoded = utf8_percent_encode(url, NON_ALPHANUMERIC).to_string();

    println!("{}", encoded);
}
