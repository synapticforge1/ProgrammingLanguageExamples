---
[dependencies]
---
// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn powerset(s: &[i32]) -> Vec<Vec<i32>> {
    // Initialize the result with an empty vector: [[]]
    let mut r: Vec<Vec<i32>> = vec![vec![]];

    for &e in s {
        // Log the current state, similar to your TS console.log
        println!("r: {:<55} e: {}", format!("{:?}", r), e);

        // Create new subsets by adding the current element 'e' to all existing subsets
        let mut updates = Vec::new();
        for x in &r {
            let mut new_subset = x.clone();
            new_subset.push(e);
            updates.push(new_subset);
        }

        // Concat the new subsets into our main result
        r.extend(updates);
    }
    r
}

fn main() {
    let s = vec![0, 1, 2, 3];
    let result = powerset(&s);

    println!("\npowersetlist({:?}) =\n  {:?}", s, result);
}
