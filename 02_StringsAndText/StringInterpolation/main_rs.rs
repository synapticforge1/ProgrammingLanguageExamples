---
[dependencies]
---
fn main() {
    let original: &str = "Mary had a %s lamb.";
    let extra: &str = "little";

    // Rust's replace takes the pattern to find and the replacement string
    let result = original.replace("%s", extra);

    println!("{}", result);
    // Output: Mary had a little lamb.
}
