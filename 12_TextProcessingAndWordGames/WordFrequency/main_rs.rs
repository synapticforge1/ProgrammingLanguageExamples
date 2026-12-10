---
[dependencies]
---
// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::HashMap;
use std::fs;

fn main() {
    let les_mis_file = "rsc/les_mis_135-0.txt";

    let n: usize = 10;

    let counts = count_words(les_mis_file);
    let mut word_vec: Vec<(&String, &(u32, usize))> = counts.iter().collect();

    // Sort by count descending; equal counts keep first-seen order
    word_vec.sort_by(|a, b| b.1 .0.cmp(&a.1 .0).then(a.1 .1.cmp(&b.1 .1)));

    println!("{:>10} {:>6}", "WORD", "COUNT");
    for (word, (count, _)) in word_vec.iter().take(n) {
        println!("{:>10} {:>6}", word, count);
    }
}

// word -> (count, index of first occurrence)
fn count_words(fname: &str) -> HashMap<String, (u32, usize)> {
    let content = fs::read_to_string(fname).expect("Should have been able to read the file");

    let mut counts: HashMap<String, (u32, usize)> = HashMap::new();

    // Filter non-alphanumeric (underscore counts as a word character, like Python's \w) and split
    for word in content
        .to_lowercase()
        .split(|c: char| !(c.is_alphanumeric() || c == '_'))
        .filter(|s| !s.is_empty())
    {
        let next = counts.len();
        counts.entry(word.to_string()).or_insert((0, next)).0 += 1;
    }

    counts
}
