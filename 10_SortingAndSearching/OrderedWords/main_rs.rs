---
[dependencies]
---
// Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::fs;

fn is_ordered(w: &str) -> bool {
    let chars: Vec<char> = w.chars().collect();
    chars.windows(2).all(|pair| pair[0] <= pair[1])
}

fn main() {
    // Path to the file in your local rsc folder
    let file_path = "rsc/unixdict.txt";

    // Read the file content
    match fs::read_to_string(file_path) {
        Ok(content) => {
            let words = content.split_whitespace();

            let mut max_len = 0;
            let mut results = Vec::new();

            for w in words {
                if is_ordered(w) {
                    let curr_len = w.len();
                    if curr_len > max_len {
                        max_len = curr_len;
                        results = vec![w.to_string()];
                    } else if curr_len == max_len {
                        results.push(w.to_string());
                    }
                }
            }

            if !results.is_empty() {
                println!("{}", results.join("\n"));
            }
        }
        Err(e) => {
            eprintln!("Error reading file {}: {}", file_path, e);
        }
    }
}
