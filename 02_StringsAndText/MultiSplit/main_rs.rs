---
[dependencies]
---
// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): Debug for a string prints it in single quotes, like Python, so the output matches main_py.py.
use std::fmt;

// We still use an Enum for internal logic, but we customize how it prints
enum Match {
    Str(String),
    Tuple(usize, usize),
}

// This implementation removes the "Str()" and "Tuple()" labels from the output
impl fmt::Debug for Match {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Match::Str(s) => write!(f, "'{}'", s),
            Match::Tuple(idx, pos) => write!(f, "({}, {})", idx, pos),
        }
    }
}

fn multisplit(text: &str, sep: &[&str]) -> Vec<Match> {
    let mut lastmatch = 0;
    let mut i = 0;
    let mut matches = Vec::new();

    while i < text.len() {
        let mut matched = false;
        for (j, &s) in sep.iter().enumerate() {
            if text[i..].starts_with(s) {
                if i > lastmatch {
                    matches.push(Match::Str(text[lastmatch..i].to_string()));
                }
                matches.push(Match::Tuple(j, i));
                i += s.len();
                lastmatch = i;
                matched = true;
                break;
            }
        }
        if !matched {
            i += 1;
        }
    }

    if i > lastmatch {
        matches.push(Match::Str(text[lastmatch..i].to_string()));
    }
    matches
}

fn main() {
    let input = "a!===b=!=c";

    // Output matches Python format: ['a', (0, 1), "=", "b", (2, 6), (1, 7), "c"]
    println!("{:?}", multisplit(input, &["==", "!=", "="]));
    println!("{:?}", multisplit(input, &["!=", "==", "="]));
}

