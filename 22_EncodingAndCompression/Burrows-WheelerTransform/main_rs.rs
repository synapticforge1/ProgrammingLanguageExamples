---
[dependencies]
---
// Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use std::io::{self, Write};

const STX: char = '\u{0002}';
const ETX: char = '\u{0003}';

/// Performs the Burrows-Wheeler Transform
fn bwt(s: &str) -> Result<String, String> {
    if s.contains(STX) || s.contains(ETX) {
        return Err("String can't contain STX or ETX".to_string());
    }

    let ss = format!("{}{}{}", STX, s, ETX);
    let chars: Vec<char> = ss.chars().collect();
    let n = chars.len();
    
    // Create the rotation table
    let mut table: Vec<String> = (0..n)
        .map(|i| {
            let mut rotation = String::new();
            for j in 0..n {
                rotation.push(chars[(i + j) % n]);
            }
            rotation
        })
        .collect();

    // Sort lexicographically (Rust strings sort by Unicode scalar values)
    table.sort();

    // Take the last character of each row
    let result: String = table
        .iter()
        .map(|row| row.chars().last().unwrap())
        .collect();

    Ok(result)
}

/// Performs the Inverse Burrows-Wheeler Transform
fn ibwt(r: &str) -> String {
    let r_chars: Vec<char> = r.chars().collect();
    let n = r_chars.len();
    let mut table: Vec<String> = vec![String::new(); n];

    for _ in 0..n {
        for j in 0..n {
            table[j] = format!("{}{}", r_chars[j], table[j]);
        }
        table.sort();
    }

    // Find the row ending with ETX
    table
        .into_iter()
        .find(|row| row.ends_with(ETX))
        .map(|row| {
            // Strip the STX and ETX markers
            row.chars()
                .filter(|&c| c != STX && c != ETX)
                .collect()
        })
        .unwrap_or_default()
}

fn make_printable(s: &str) -> String {
    s.replace(STX, "^").replace(ETX, "|")
}

fn main() {
    let tests = vec![
        "banana",
        "appellee",
        "dogwood",
        "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
        "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
        "\u{0002}ABC\u{0003}",
    ];

    for test in tests {
        let t_printable = make_printable(test);
        print!("{}", t_printable);
        io::stdout().flush().unwrap();

        match bwt(test) {
            Ok(r) => {
                let r_printable = make_printable(&r);
                println!("\n --> {}", r_printable);
                
                let decoded = ibwt(&r);
                let d_printable = make_printable(&decoded);
                println!(" --> {}\n", d_printable);
            }
            Err(e) => {
                println!("\n --> {}", e);
            }
        }
    }
}