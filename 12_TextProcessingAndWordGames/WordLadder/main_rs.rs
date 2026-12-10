---
[dependencies]
---
// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::{HashMap, VecDeque};
use std::fs;

type WordMap = Vec<(String, Vec<usize>)>;

fn build_map(words: Vec<String>) -> WordMap {
    // Buckets are kept in first-seen order (like Python's dict) so the output does not depend on hash order
    let mut bucket_ids: HashMap<String, usize> = HashMap::new();
    let mut buckets: Vec<Vec<usize>> = Vec::new();
    let mut adj_map: WordMap = words.into_iter().map(|w| (w, Vec::new())).collect();

    for i in 0..adj_map.len() {
        let word = &adj_map[i].0;
        for j in 0..word.len() {
            let mut pattern = word.clone();
            // Handle multi-byte characters safely, though unixdict is usually ASCII
            if let Some((offset, _)) = pattern.char_indices().nth(j) {
                pattern.replace_range(offset..offset+1, "_");
                let id = *bucket_ids.entry(pattern).or_insert_with(|| {
                    buckets.push(Vec::new());
                    buckets.len() - 1
                });
                buckets[id].push(i);
            }
        }
    }

    for neighbors in &buckets {
        for &i in neighbors {
            for &j in neighbors {
                if i != j {
                    adj_map[i].1.push(j);
                }
            }
        }
    }
    adj_map
}

fn find_path(map: &WordMap, start: &str, end: &str) -> String {
    // Fixed: Use &w to reference the string instead of &&w to move it
    let start_idx = match map.iter().position(|(w, _)| w == start) {
        Some(i) => i,
        None => return format!("Word '{}' not in dictionary.", start),
    };

    if !map.iter().any(|(w, _)| w == end) {
        return format!("Word '{}' not in dictionary.", end);
    }

    let mut queue = VecDeque::from([start_idx]);
    let mut visited: HashMap<usize, isize> = HashMap::from([(start_idx, -1)]);

    while let Some(curr) = queue.pop_front() {
        for &neighbor in &map[curr].1 {
            if !visited.contains_key(&neighbor) {
                visited.insert(neighbor, curr as isize);
                if map[neighbor].0 == end {
                    let mut path = Vec::new();
                    let mut temp = neighbor as isize;
                    while temp != -1 {
                        path.push(map[temp as usize].0.clone());
                        temp = *visited.get(&(temp as usize)).unwrap();
                    }
                    path.reverse();
                    return path.join(" -> ");
                }
                queue.push_back(neighbor);
            }
        }
    }
    format!("{} can not be turned into {}", start, end)
}

fn main() {
    let dico_path = "rsc/unixdict.txt";
    
    match fs::read_to_string(dico_path) {
        Ok(content) => {
            let words: Vec<String> = content
                .lines()
                .map(|s| s.trim().to_lowercase())
                .filter(|s| !s.is_empty())
                .collect();

            let map = build_map(words);

            let tests = [
                ("boy", "man"),
                ("girl", "lady"),
                ("john", "jane"),
                ("alien", "drool"),
                ("child", "adult"),
            ];

            for (w1, w2) in tests {
                println!("{}", find_path(&map, w1, w2));
            }
        }
        Err(_) => println!("Error: Could not read file at {}", dico_path),
    }
}