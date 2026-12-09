---
[dependencies]
---

fn strip_chars(s: &str, r: &str) -> String {
    s.chars().filter(|c| !r.contains(*c)).collect()
}

fn main() {
    let input = "She was a soul stripper. She took my heart!";
    let to_remove = "aei";

    let result = strip_chars(input, to_remove);
    println!("{}", result);
    // Output: Sh ws  soul stppr. Sh tk my hrt!
}
