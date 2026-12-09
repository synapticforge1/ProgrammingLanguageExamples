---
[dependencies]
---
fn main() {
    // In Rust, strings are UTF-8 by default.
    // .as_bytes() provides a view of the underlying byte array.
    let bytes = "Hello, World!".as_bytes();

    println!("{}", bytes.len());
    // Output: 13
}
