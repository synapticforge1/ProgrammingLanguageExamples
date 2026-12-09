---
[dependencies]
---
// main.rs
use std::collections::HashMap;
use std::fs;
use std::io::{self, Write};

fn main() {
    let les_mis_file = "rsc/les_mis_135-0.txt";

    print!("How many?: ");
    io::stdout().flush().unwrap();

    let mut input = String::new();
    io::stdin()
        .read_line(&mut input)
        .expect("Failed to read line");
    let n: usize = input.trim().parse().expect("Please type a number!");

    let counts = count_words(les_mis_file);
    let mut word_vec: Vec<(&String, &u32)> = counts.iter().collect();

    // Sort by count descending
    word_vec.sort_by(|a, b| b.1.cmp(a.1));

    println!("{:>10} {:>6}", "WORD", "COUNT");
    for (word, count) in word_vec.iter().take(n) {
        println!("{:>10} {:>6}", word, count);
    }
}

fn count_words(fname: &str) -> HashMap<String, u32> {
    let content = fs::read_to_string(fname).expect("Should have been able to read the file");

    let mut counts = HashMap::new();

    // Filter non-alphanumeric and split
    for word in content
        .to_lowercase()
        .split(|c: char| !c.is_alphanumeric())
        .filter(|s| !s.is_empty())
    {
        *counts.entry(word.to_string()).or_insert(0) += 1;
    }

    counts
}
