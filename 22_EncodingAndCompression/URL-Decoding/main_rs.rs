---
[dependencies]
urlencoding = "2.1.3"
---

use urlencoding::decode;

fn main() {
    // The decode function returns a Result (in case of invalid UTF-8)
    // .expect() handles the potential error by panicking with a message
    let encoded = "http%3A%2F%2Ffoo%20bar%2F";
    let decoded = decode(encoded).expect("UTF-8");

    println!("{}", decoded);
}
