---
[dependencies]
---
// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use std::collections::HashMap;

fn next_from(w: &mut HashMap<String, Vec<String>>, name: String) -> String {
    let mut current_name = name;
    loop {
        // Access the current list of values for the name
        let values = w.get_mut(&current_name).unwrap();
        
        // Rotate the elements: take the first and move it to the end
        let nxt = values.remove(0);
        values.push(nxt.clone());

        // Check if the first character of the retrieved string is a digit
        if nxt.chars().next().map_or(false, |c| c.is_ascii_digit()) {
            return nxt;
        }
        
        // Otherwise, treat the string as the next key to look up
        current_name = nxt;
    }
}

fn main() {
    let groups = "
        A: 1 2 3
        A: 1 B 2; B: 3 4
        A: 1 D D; D: 6 7 8
        A: 1 B C; B: 3 4; C: 5 B"
        .trim()
        .lines();

    for group in groups {
        println!("Intersecting Number Wheel group:\n  {}", group.trim());
        
        let mut wheel: HashMap<String, Vec<String>> = HashMap::new();
        let mut first_key: Option<String> = None;

        // Parse each group segment separated by ';'
        for segment in group.trim().split(';') {
            let parts: Vec<&str> = segment.trim().split_whitespace().collect();
            if parts.is_empty() { continue; }

            // "A:" -> "A"
            let name = parts[0][..parts[0].len() - 1].to_string();
            let values: Vec<String> = parts[1..].iter().map(|&s| s.to_string()).collect();

            if first_key.is_none() {
                first_key = Some(name.clone());
            }
            wheel.insert(name, values);
        }

        // Generate 20 numbers
        let mut results = Vec::new();
        if let Some(ref start_node) = first_key {
            for _ in 0..20 {
                results.push(next_from(&mut wheel, start_node.clone()));
            }
        }

        println!("  Generates:\n    {} ...\n", results.join(" "));
    }
}