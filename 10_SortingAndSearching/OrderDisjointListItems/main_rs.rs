---
[dependencies]
---
// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::HashSet;
use std::hash::Hash;

fn order_disjoint_list_items<T>(data: &mut Vec<T>, items: &Vec<T>)
where
    T: Eq + Hash + Clone,
{
    let mut item_indices: Vec<usize> = Vec::new();
    let unique_items: HashSet<&T> = items.iter().collect();

    for item in unique_items {
        // Fix 1: Dereference 'i' and compare against 'item'
        // Using |i| *i == *item ensures we compare the values themselves
        let item_count = items.iter().filter(|&i| i == item).count();
        let mut last_idx = 0;
        
        for _ in 0..item_count {
            // Fix 2: Dereference 'x' in the position closure
            if let Some(pos) = data[last_idx..].iter().position(|x| x == item) {
                let actual_pos = pos + last_idx;
                item_indices.push(actual_pos);
                last_idx = actual_pos + 1;
            }
        }
    }

    item_indices.sort();

    for (idx, item) in item_indices.into_iter().zip(items.iter()) {
        data[idx] = item.clone();
    }
}

fn main() {
    let test_data = vec![
        ("the cat sat on the mat", "mat cat"),
        ("the cat sat on the mat", "cat mat"),
        ("ABCABCABC", "CACA"),
        ("ABCABDABE", "EADA"),
        ("AB", "B"),
        ("AB", "BA"),
        ("ABBA", "BA"),
        ("", ""),
        ("A", "A"),
        ("AB", ""),
        ("ABBA", "AB"),
        ("ABAB", "AB"),
        ("ABAB", "BABA"),
        ("ABCCBA", "ACAC"),
        ("ABCCBA", "CACA"),
    ];

    for (d_str, i_str) in test_data {
        // Convert to Vec<String> or Vec<char> to match Python's list behavior
        let mut data: Vec<String> = if d_str.contains(' ') || d_str == "the cat sat on the mat" {
            d_str.split_whitespace().map(|s| s.to_string()).collect()
        } else {
            d_str.chars().map(|c| c.to_string()).collect()
        };

        let items: Vec<String> = if i_str.contains(' ') || i_str == "mat cat" || i_str == "cat mat"
        {
            i_str.split_whitespace().map(|s| s.to_string()).collect()
        } else {
            i_str.chars().map(|c| c.to_string()).collect()
        };

        let formatted_data = format!("'{}'", data.join(" "));
        let formatted_items = format!("'{}'", items.join(" "));

        print!(
            "Data M: {:<24} Order N: {:<9} ",
            formatted_data, formatted_items
        );

        order_disjoint_list_items(&mut data, &items);

        println!("-> M' '{}'", data.join(" "));
    }
}
