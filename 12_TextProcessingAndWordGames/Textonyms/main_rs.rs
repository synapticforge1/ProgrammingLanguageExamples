---
[dependencies]
---
// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::{HashMap, HashSet};
use std::fs::File;
use std::io::{self, BufRead};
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
    let local_path = "rsc/unixdict.txt";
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

    println!("Read {} words from '{}'", total_count, local_path);

    // Report (same wording as the Rosetta Code Python solution)
    let more_than_1 = num2words.values().filter(|v| v.len() > 1).count();
    let max_per_num = num2words.values().map(|v| v.len()).max().unwrap_or(0);
    println!(
        "\nThere are {} words in {} which can be represented by the Textonyms mapping.",
        total_count - reject,
        local_path
    );
    println!(
        "They require {} digit combinations to represent them.",
        num2words.len()
    );
    println!("{} digit combinations represent Textonyms.", more_than_1);
    println!(
        "\nThe numbers mapping to the most words map to {} words each:",
        max_per_num
    );
    let mut most: Vec<(&String, &Vec<String>)> = num2words
        .iter()
        .filter(|(_, v)| v.len() == max_per_num)
        .collect();
    most.sort();
    for (num, words) in most {
        println!("  {} maps to: {}", num, words.join(", "));
    }

    // 3. Interactive Conversion (fixed moves instead of stdin, so the output is deterministic)
    let script = ["269", "paw", "home", "12", "9999999999", ""];
    for input in script {
        println!("\nType a number or a word to get the translation and textonyms: {}", input);
        let input = input.trim().to_lowercase();

        if input.is_empty() {
            println!("Thank you");
            break;
        }

        if input.chars().all(|c| ('2'..='9').contains(&c)) {
            if let Some(matches) = num2words.get(&input) {
                println!(
                    "  Number {} has the following textonyms in the dictionary: {}",
                    input,
                    matches.join(", ")
                );
            } else {
                println!("  Number {} has no textonyms in the dictionary.", input);
            }
        } else if input.chars().all(|c| ch2num.contains_key(&c)) {
            let num: String = input
                .chars()
                .filter_map(|c| ch2num.get(&c).cloned())
                .collect();
            let status = if word_set.contains(&input) { "" } else { "n't" };
            let textonyms = num2words
                .get(&num)
                .map(|v| v.join(", "))
                .unwrap_or_default();
            println!(
                "  Word {} is{} in the dictionary and is number {} with textonyms: {}",
                input, status, num, textonyms
            );
        } else {
            println!("  I don't understand '{}'", input);
        }
    }
}
