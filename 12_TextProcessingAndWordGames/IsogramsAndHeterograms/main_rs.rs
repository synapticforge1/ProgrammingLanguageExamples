---
[dependencies]
---
// Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use std::collections::{HashMap, HashSet};
use std::fs;

fn main() {
    // 1. Reading lines from file
    // Note: Rust uses "/" for cross-platform paths; "\\" is Windows-specific.
    let content = fs::read_to_string("rsc/unixdict.txt")
        .expect("Should have been able to read the file");
    
    let words: Vec<&str> = content.lines().map(|line| line.trim()).collect();

    // 2. Grouping words by their character count uniqueness
    let mut isograms: HashMap<usize, Vec<String>> = HashMap::new();

    for word in words {
        if word.is_empty() { continue; }

        let mut char_counts = HashMap::new();
        for ch in word.to_lowercase().chars() {
            *char_counts.entry(ch).or_insert(0) += 1;
        }

        let counts: Vec<i32> = char_counts.values().cloned().collect();
        let unique_counts: HashSet<i32> = counts.iter().cloned().collect();

        // If all characters appear the same number of times, it's an isogram
        if unique_counts.len() == 1 {
            let key = counts[0] as usize;
            isograms.entry(key).or_insert_with(Vec::new).push(word.to_string());
        }
    }

    // Sorting every group: longest first, then alphabetically
    for list in isograms.values_mut() {
        list.sort_by(|a, b| b.len().cmp(&a.len()).then(a.cmp(b)));
    }

    // 3. Sorting the keys in reverse order
    let mut keys: Vec<usize> = isograms.keys().cloned().collect();
    keys.sort_by(|a, b| b.cmp(a));

    // 4. Printing the isograms (k > 1)
    for k in &keys {
        if *k > 1 {
            let words_list = isograms.get(k).unwrap();
            // Sorting: Longest first, then alphabetically
            let mut sorted_words = words_list.clone();
            sorted_words.sort_by(|a, b| b.len().cmp(&a.len()).then(a.cmp(b)));
            
            println!("({}) {}-isograms: {}", sorted_words.len(), k, py_list(&sorted_words));
        }
    }

    // 5. Filtering and printing large heterograms (k=1)
    let min_chars = 10;
    if let Some(heterograms) = isograms.get(&1) {
        let large_heterograms: Vec<&String> = heterograms
            .iter()
            .filter(|word| word.len() > min_chars)
            .collect();

        println!("\n({}) heterograms with more than {} chars:", large_heterograms.len(), min_chars);
        println!("{}", py_list(&large_heterograms));
    }
}

// Formats a list like Python's repr: ['a', 'b']
fn py_list<S: AsRef<str>>(items: &[S]) -> String {
    let parts: Vec<String> = items.iter().map(|s| format!("'{}'", s.as_ref())).collect();
    format!("[{}]", parts.join(", "))
}
