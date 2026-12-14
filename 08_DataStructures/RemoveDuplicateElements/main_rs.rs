---
[dependencies]
---
// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): strings print in single quotes, matching main_py.py (they printed in double quotes).
use std::collections::HashSet;
use std::fmt;

#[derive(Hash, Eq, PartialEq, Clone)]
enum Item {
    Num(i32),
    Str(&'static str),
}

// Implement Display to control how each item looks when printed
impl fmt::Display for Item {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        match self {
            Item::Num(n) => write!(f, "{}", n),
            Item::Str(s) => write!(f, "'{}'", s), // Single quotes for strings, as Python prints them
        }
    }
}

fn main() {
    let items = vec![
        Item::Num(1), Item::Num(2), Item::Num(3), 
        Item::Str("a"), Item::Str("b"), Item::Str("c"), 
        Item::Num(2), Item::Num(3), Item::Num(4), 
        Item::Str("b"), Item::Str("c"), Item::Str("d")
    ];

    let mut unique = Vec::new();
    let mut seen = HashSet::new();

    for item in items {
        if seen.insert(item.clone()) {
            unique.push(item);
        }
    }

    // Convert items to strings and join them for a clean "Python-like" print
    let output = unique
        .iter()
        .map(|x| x.to_string())
        .collect::<Vec<_>>()
        .join(", ");

    println!("[{}]", output);
}