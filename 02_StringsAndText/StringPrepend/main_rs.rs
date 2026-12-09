---
[dependencies]
---
fn main() {
    let mut s: String = String::from("12345678");

    // By concatenation/insertion
    s.insert(0, '0');

    println!("{}", s);
}
