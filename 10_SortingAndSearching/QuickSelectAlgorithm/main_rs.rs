---
[dependencies]
rand = "0.10.1"
---
// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): rand 0.10.1 or later (the release candidate has a known security problem).
use rand::{rng, RngExt}; 

fn partition(vector: &mut [i32], left: usize, right: usize, pivot_index: usize) -> usize {
    vector.swap(pivot_index, right);
    let mut store_index = left;
    
    for i in left..right {
        if vector[i] < vector[right] {
            vector.swap(store_index, i);
            store_index += 1;
        }
    }
    vector.swap(right, store_index);
    store_index
}

fn select(vector: &mut [i32], mut k: usize) -> i32 {
    let mut left = 0;
    let mut right = vector.len() - 1;

    loop {
        if left == right {
            return vector[left];
        }

        // Updated for rand 0.10:
        // 'gen_range' is now 'random_range'
        let pivot_index = rng().random_range(left..=right);
        let pivot_new_index = partition(vector, left, right, pivot_index);
        let pivot_dist = pivot_new_index - left;

        if pivot_dist == k {
            return vector[pivot_new_index];
        } else if k < pivot_dist {
            right = pivot_new_index - 1;
        } else {
            k -= pivot_dist + 1;
            left = pivot_new_index + 1;
        }
    }
}

fn main() {
    let v = vec![9, 8, 7, 6, 5, 0, 1, 2, 3, 4];
    
    let mut results = Vec::new();
    for i in 0..10 {
        let mut v_copy = v.clone();
        results.push(select(&mut v_copy, i));
    }
    
    println!("{:?}", results);
}