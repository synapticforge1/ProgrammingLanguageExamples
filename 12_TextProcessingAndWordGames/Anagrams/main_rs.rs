---
[dependencies]
---
// Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use std::collections::HashMap;
use std::fs::File;
use std::io::{BufRead, BufReader};
use std::path::Path;

fn main() {
    // Looks for 'unixdict.txt' in the current working directory
    let path = Path::new("rsc/unixdict.txt");
    let file = match File::open(&path) {
        Ok(file) => file,
        Err(_) => {
            eprintln!("Could not find unixdict.txt in the current directory");
            return;
        }
    };

    let reader = BufReader::new(file);
    let mut anagrams: HashMap<String, Vec<String>> = HashMap::new();
    let mut order: Vec<String> = Vec::new(); // keys in first-seen order, so the output is deterministic

    for line in reader.lines() {
        if let Ok(word) = line {
            let word = word.trim().to_string();
            if word.is_empty() { continue; }

            // Create a sorted key of the characters
            let mut chars: Vec<char> = word.chars().collect();
            chars.sort_by(|a, b| a.cmp(b));
            let sorted_key: String = chars.into_iter().collect();

            if !anagrams.contains_key(&sorted_key) { order.push(sorted_key.clone()); }
            anagrams.entry(sorted_key).or_insert(Vec::new()).push(word);
        }
    }

    // Find maximum length
    let max_count = anagrams.values()
        .map(|v| v.len())
        .max()
        .unwrap_or(0);

    // Print results
    for key in &order {
        let group = &anagrams[key];
        if group.len() == max_count {
            let quoted: Vec<String> = group.iter().map(|w| format!("'{}'", w)).collect();
            println!("[{}]", quoted.join(", "));
        }
    }
}