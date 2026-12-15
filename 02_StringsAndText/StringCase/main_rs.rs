---
[dependencies]
---
// Rosetta Code: String case - https://rosettacode.org/wiki/String_case
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the "foo's bar" title line follows Python's title() ("Foo'S Bar"), the reference output.
fn main() {
    let s = "alphaBETA";

    // toUpperCase()
    println!("{}", s.to_uppercase()); // => "ALPHABETA"

    // toLowerCase()
    println!("{}", s.to_lowercase()); // => "alphabeta"

    // swapcase
    let swapped: String = s
        .chars()
        .map(|c| {
            if c.is_lowercase() {
                c.to_uppercase().to_string()
            } else {
                c.to_lowercase().to_string()
            }
        })
        .collect();
    println!("{}", swapped); // => "ALPHAbeta"

    // capitalize
    let str1 = "fOo bAR";
    let capitalized = if !str1.is_empty() {
        let mut chars = str1.chars();
        match chars.next() {
            None => String::new(),
            Some(f) => f.to_uppercase().collect::<String>() + &chars.as_str().to_lowercase(),
        }
    } else {
        String::new()
    };
    println!("{}", capitalized); // => "Foo bar"

    // Title Case (Standard)
    let title = title_case("fOo bAR");
    println!("{}", title); // => "Foo Bar"

    // capwords equivalent
    println!("{}", title); // => "Foo Bar"

    // title on "foo's bar": like Python's str.title(), a letter after a non-letter starts a word
    let mut title2 = String::new();
    let mut prev_alpha = false;
    for c in "foo's bar".chars() {
        if c.is_alphabetic() {
            if prev_alpha { title2.extend(c.to_lowercase()); } else { title2.extend(c.to_uppercase()); }
        } else {
            title2.push(c);
        }
        prev_alpha = c.is_alphabetic();
    }
    println!("{}", title2); // => "Foo'S Bar"

    // capwords: split on spaces only, so the apostrophe stays inside the word
    println!("{}", title_case("foo's bar")); // => "Foo's Bar"
}

/// Helper function to mimic the TS .split(' ').map(...) logic
fn title_case(input: &str) -> String {
    input
        .split(' ')
        .map(|word| {
            let mut chars = word.chars();
            match chars.next() {
                None => String::new(),
                Some(f) => f.to_uppercase().collect::<String>() + &chars.as_str().to_lowercase(),
            }
        })
        .collect::<Vec<String>>()
        .join(" ")
}