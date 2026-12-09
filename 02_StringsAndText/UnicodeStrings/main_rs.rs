---
[dependencies]
---
// main.rs
fn main() {
    let u = "abcdé";

    // .chars() returns an iterator over Unicode scalars
    // .last() gets the final one (Option<char>)
    if let Some(last_char) = u.chars().last() {
        // Casting a char to u32 is the equivalent of ord()
        println!("{}", last_char as u32);
    }
}
