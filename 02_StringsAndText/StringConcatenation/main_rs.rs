---
[dependencies]
---
fn main() {
    let s1 = "hello"; // This is a &str (string slice)
    println!("{} world", s1);

    let s2 = format!("{} world", s1); // format! creates a new String
    println!("{}", s2);
}
