---
[dependencies]
---
// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// main.rs

fn get_code(c: char) -> &'static str {
    match c.to_ascii_uppercase() {
        'B' | 'F' | 'P' | 'V' => "1",
        'C' | 'G' | 'J' | 'K' | 'Q' | 'S' | 'X' | 'Z' => "2",
        'D' | 'T' => "3",
        'L' => "4",
        'M' | 'N' => "5",
        'R' => "6",
        'H' | 'W' => "-",
        _ => "",
    }
}

fn soundex(s: &str) -> String {
    if s.is_empty() {
        return String::new();
    }

    let first_char = s.chars().next().unwrap().to_ascii_uppercase();
    let mut result = String::from(first_char);
    let mut prev = get_code(first_char);
    let mut count = 1;

    for c in s.chars().skip(1) {
        if count == 4 {
            break;
        }
        let curr = get_code(c);
        if !curr.is_empty() && curr != "-" && curr != prev {
            result.push_str(curr);
            count += 1;
        }
        if curr != "-" {
            prev = curr;
        }
    }

    // Pad to 4 characters with '0'
    while result.len() < 4 {
        result.push('0');
    }
    result.chars().take(4).collect()
}

fn main() {
    let pairs = [
        ("Ashcraft", "A261"),
        ("Ashcroft", "A261"),
        ("Gauss", "G200"),
        ("Ghosh", "G200"),
        ("Hilbert", "H416"),
        ("Heilbronn", "H416"),
        ("Lee", "L000"),
        ("Lloyd", "L300"),
        ("Moses", "M220"),
        ("Pfister", "P236"),
        ("Robert", "R163"),
        ("Rupert", "R163"),
        ("Rubin", "R150"),
        ("Tymczak", "T522"),
        ("Soundex", "S532"),
        ("Example", "E251"),
    ];

    for (name, code) in pairs {
        let res = soundex(name);
        // {name:<9} in Python is equivalent to {0: <9} in Rust's println!
        println!("{:<9} -> {} -> {}", name, code, res == code);
    }
}
