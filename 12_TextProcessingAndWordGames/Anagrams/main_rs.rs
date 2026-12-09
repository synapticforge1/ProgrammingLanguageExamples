---
[dependencies]
---

use std::collections::HashMap;
use std::fs::File;
use std::io::{BufRead, BufReader};
use std::path::Path;

fn main() {
    // Looks for 'unixdict.txt' in the current working directory
    let path = Path::new("rsc\\unixdict.txt");
    let file = match File::open(&path) {
        Ok(file) => file,
        Err(_) => {
            eprintln!("Could not find unixdict.txt in the current directory");
            return;
        }
    };

    let reader = BufReader::new(file);
    let mut anagrams: HashMap<String, Vec<String>> = HashMap::new();

    for line in reader.lines() {
        if let Ok(word) = line {
            let word = word.trim().to_string();
            if word.is_empty() { continue; }

            // Create a sorted key of the characters
            let mut chars: Vec<char> = word.chars().collect();
            chars.sort_by(|a, b| a.cmp(b));
            let sorted_key: String = chars.into_iter().collect();

            anagrams.entry(sorted_key).or_insert(Vec::new()).push(word);
        }
    }

    // Find maximum length
    let max_count = anagrams.values()
        .map(|v| v.len())
        .max()
        .unwrap_or(0);

    // Print results
    for group in anagrams.values() {
        if group.len() == max_count {
            println!("{:?}", group);
        }
    }
}