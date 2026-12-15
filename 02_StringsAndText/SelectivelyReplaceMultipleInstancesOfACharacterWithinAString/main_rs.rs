---
[dependencies]
---
// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use std::collections::HashMap;

fn tr_string(old_string: &str, rep_dict: &HashMap<char, HashMap<usize, String>>) -> String {
    let mut seen = HashMap::new();
    let mut new_chars = String::new();

    for c in old_string.chars() {
        // Increment the count for the current character
        let count = seen.entry(c).and_modify(|e| *e += 1).or_insert(1);
        let i = *count;

        // Check if a replacement exists for this character at this specific occurrence
        if let Some(inner_map) = rep_dict.get(&c) {
            if let Some(replacement) = inner_map.get(&i) {
                new_chars.push_str(replacement);
                continue;
            }
        }
        
        // Default to the original character
        new_chars.push(c);
    }

    new_chars
}

fn main() {
    // Constructing the replacement map
    let mut rep = HashMap::new();

    let mut a_map = HashMap::new();
    a_map.insert(1, "A".to_string());
    a_map.insert(2, "B".to_string());
    a_map.insert(4, "C".to_string());
    a_map.insert(5, "D".to_string());
    rep.insert('a', a_map);

    let mut b_map = HashMap::new();
    b_map.insert(1, "E".to_string());
    rep.insert('b', b_map);

    let mut r_map = HashMap::new();
    r_map.insert(2, "F".to_string());
    rep.insert('r', r_map);

    let input = "abracadabra";
    let result = tr_string(input, &rep);

    println!("{} -> {}", input, result);
}