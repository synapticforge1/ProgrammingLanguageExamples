---
[dependencies]
---
// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::HashSet;

/// Sorts the values at specified indices in-place.
fn sort_disjoint_sublist(data: &mut [i32], indices: &HashSet<usize>) {
    // 1. Get the indices as a sorted vector so we replace them in the correct positions
    let mut sorted_indices: Vec<usize> = indices.iter().cloned().collect();
    sorted_indices.sort_unstable();

    // 2. Extract the values at those indices and sort them
    let mut values: Vec<i32> = sorted_indices.iter().map(|&i| data[i]).collect();
    values.sort_unstable();

    // 3. Put the sorted values back into the original data slice
    for (idx, val) in sorted_indices.into_iter().zip(values) {
        data[idx] = val;
    }
}

fn main() {
    let mut d = vec![7, 6, 5, 4, 3, 2, 1, 0];
    let mut i = HashSet::new();
    i.insert(6);
    i.insert(1);
    i.insert(7);

    sort_disjoint_sublist(&mut d, &i);
    println!("{:?}", d);
    // Output: [7, 0, 5, 4, 3, 2, 1, 6]
}
