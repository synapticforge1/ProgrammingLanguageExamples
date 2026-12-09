---
[dependencies]
---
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

    // title on "foo's bar"
    let title2 = title_case("foo's bar");
    println!("{}", title2); // => "Foo's Bar"

    // capwords same
    println!("{}", title2); // => "Foo's Bar"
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