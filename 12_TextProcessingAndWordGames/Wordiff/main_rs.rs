---
[dependencies]
rand = "0.10.0-rc.8"
---
use std::collections::HashSet;
use std::fs::File;
use std::io::{self, BufRead, Write};
use std::path::Path;

// Updated imports for rand v0.10+
use rand::rng; 
use rand::prelude::IndexedRandom; 

fn load_dictionary(path: &Path) -> HashSet<String> {
    let file = File::open(path).expect("Could not open words.txt. Ensure it is in rsc/");
    let reader = io::BufReader::new(file);
    
    reader.lines()
        .filter_map(|l| l.ok())
        .map(|l| l.trim().to_lowercase())
        .filter(|l| l.len() >= 3 && l.chars().all(|c| c.is_ascii_lowercase()))
        .collect()
}

fn is_wordiff(word: &str, prev: &str, history: &HashSet<String>, dic: &HashSet<String>) -> bool {
    if !dic.contains(word) {
        println!("Not in dictionary.");
        return false;
    }
    if history.contains(word) {
        println!("Already used.");
        return false;
    }

    let w_chars: Vec<char> = word.chars().collect();
    let p_chars: Vec<char> = prev.chars().collect();

    match (w_chars.len() as i32) - (p_chars.len() as i32) {
        0 => { // Change exactly one
            w_chars.iter().zip(p_chars.iter()).filter(|(a, b)| a != b).count() == 1
        },
        1 => { // Insertion
            (0..w_chars.len()).any(|i| {
                let mut temp = w_chars.clone();
                temp.remove(i);
                temp == p_chars
            })
        },
        -1 => { // Removal
            (0..p_chars.len()).any(|i| {
                let mut temp = p_chars.clone();
                temp.remove(i);
                temp == w_chars
            })
        },
        _ => false,
    }
}

fn main() {
    println!("--- WELCOME TO WORDIFF (RUST) ---");
    println!("HOW TO PLAY: Change, add, or remove exactly ONE letter.");
    println!("--------------------------");

    let dict_path = Path::new("rsc").join("words.txt");
    let dic = load_dictionary(&dict_path);
    
    let dic_3_4: Vec<String> = dic.iter()
        .filter(|w| w.len() == 3 || w.len() == 4)
        .cloned()
        .collect();

    // Use rand::rng() instead of thread_rng() for v0.10+
    let mut current = dic_3_4.choose(&mut rng())
        .expect("Dictionary is empty!")
        .clone();
    
    let mut history = HashSet::new();
    history.insert(current.clone());

    println!("Starting word: {}", current);

    loop {
        print!("User ({}): ", current);
        io::stdout().flush().unwrap();

        let mut input = String::new();
        io::stdin().read_line(&mut input).unwrap();
        let word = input.trim().to_lowercase();

        if is_wordiff(&word, &current, &history, &dic) {
            history.insert(word.clone());
            current = word;
        } else {
            println!("GAME OVER!");
            break;
        }
    }
}