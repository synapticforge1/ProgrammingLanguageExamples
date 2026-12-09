---
[dependencies]
---
fn main() {
    // In Rust, we use Option to represent a value that could be "null"
    let x: Option<i32> = None;

    // We use pattern matching or is_none() to check the state
    if x.is_none() {
        println!("x is None");
    } else {
        println!("x is not None");
    }
}
