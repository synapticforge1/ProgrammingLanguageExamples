---
[dependencies]
---
// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::HashMap;
use std::fs;
use std::env;

const GRID: &str = "
N 	D 	E
O 	K 	G
E 	L 	W
";

fn get_counts(s: &str) -> HashMap<char, i32> {
    let mut counts = HashMap::new();
    for c in s.chars() {
        *counts.entry(c).or_insert(0) += 1;
    }
    counts
}

fn main() {
    // 1. Prepare the grid
    let chars: String = GRID.to_lowercase()
        .split_whitespace()
        .collect::<Vec<_>>()
        .join("");
    
    let grid_counts = get_counts(&chars);
    // Get the middle char (index 4)
    let mid = chars.chars().nth(4).expect("Grid is too short");

    // 2. Resolve path to rsc/unixdict.txt
    let mut path = env::current_dir().expect("Couldn't get CWD");
    path.push("rsc");
    path.push("unixdict.txt");

    let content = fs::read_to_string(path).expect("Could not read file");
    
    // 3. Solve - Note the change to Vec<String>
    let found: Vec<String> = content
        .lines()
        .map(|w| w.trim().to_lowercase()) // This creates a new String
        .filter(|w| w.len() > 2 && w.len() < 10)
        .filter(|w| {
            if !w.contains(mid) { return false; }
            let word_counts = get_counts(w);
            word_counts.iter().all(|(c, count)| {
                grid_counts.get(c).unwrap_or(&0) >= count
            })
        })
        .collect(); // Now collecting owned Strings into Vec<String>

    println!("Found {} words:", found.len());
    for word in found {
        println!("{}", word);
    }
}