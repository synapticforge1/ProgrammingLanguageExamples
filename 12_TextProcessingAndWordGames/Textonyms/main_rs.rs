---
[dependencies]
---
use std::collections::{HashMap, HashSet};
use std::fs::File;
use std::io::{self, BufRead, Write};
use std::path::Path;

fn main() {
    // 1. Setup Mapping
    let mut ch2num = HashMap::new();
    let groups = ["abc", "def", "ghi", "jkl", "mno", "pqrs", "tuv", "wxyz"];
    for (i, group) in groups.iter().enumerate() {
        for ch in group.chars() {
            ch2num.insert(ch, (i + 2).to_string());
        }
    }

    // 2. Read File
    let path = Path::new("rsc").join("unixdict.txt");
    let file = File::open(&path).expect("Could not open file in rsc/unixdict.txt");
    let reader = io::BufReader::new(file);

    let mut num2words: HashMap<String, Vec<String>> = HashMap::new();
    let mut word_set = HashSet::new();
    let mut total_count = 0;
    let mut reject = 0;

    for line in reader.lines() {
        if let Ok(word) = line {
            let word = word.trim().to_lowercase();
            total_count += 1;

            let mut num_key = String::new();
            let mut valid = true;
            for ch in word.chars() {
                if let Some(digit) = ch2num.get(&ch) {
                    num_key.push_str(digit);
                } else {
                    valid = false;
                    break;
                }
            }

            if valid {
                num2words
                    .entry(num_key)
                    .or_insert(Vec::new())
                    .push(word.clone());
                word_set.insert(word);
            } else {
                reject += 1;
            }
        }
    }

    println!("Read {} words. Rejections: {}", total_count, reject);

    // 3. Interactive Conversion
    loop {
        print!("\nType a number or word (Enter to quit): ");
        io::stdout().flush().unwrap();

        let mut input = String::new();
        io::stdin().read_line(&mut input).unwrap();
        let input = input.trim().to_lowercase();

        if input.is_empty() {
            break;
        }

        if input.chars().all(|c| c.is_digit(10)) {
            if let Some(matches) = num2words.get(&input) {
                println!("  Matches: {}", matches.join(", "));
            } else {
                println!("  No textonyms found.");
            }
        } else {
            let num: String = input
                .chars()
                .filter_map(|c| ch2num.get(&c).cloned())
                .collect();
            let status = if word_set.contains(&input) {
                "is"
            } else {
                "is NOT"
            };
            let textonyms = num2words
                .get(&num)
                .map(|v| v.join(", "))
                .unwrap_or_default();
            println!(
                "  Word '{}' {} in dictionary. Number: {}. Textonyms: {}",
                input, status, num, textonyms
            );
        }
    }
}
