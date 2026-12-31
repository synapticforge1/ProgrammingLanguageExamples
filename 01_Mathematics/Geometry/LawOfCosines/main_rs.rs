---
[dependencies]
---
// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the triples print as Python tuples, (3, 4, 5), as main_py.py does, and are sorted in full (HashSet order is random,
// so sorting on the first element alone left ties such as (3, 3, 3) and (3, 7, 8) in a random order).
use std::collections::HashSet;

fn method1(n: usize) -> (Vec<Vec<i32>>, Vec<Vec<i32>>, Vec<Vec<i32>>) {
    let squares: Vec<i32> = (0..=n).map(|x| (x * x) as i32).collect();
    let sqrset: HashSet<i32> = squares.iter().cloned().collect();

    // Using String to mimic your JSON.stringify approach for uniqueness
    let mut tri90: HashSet<String> = HashSet::new();
    let mut tri60: HashSet<String> = HashSet::new();
    let mut tri120: HashSet<String> = HashSet::new();

    for a in 1..=n {
        let a2 = squares[a];
        for b in 1..=a {
            let b2 = squares[b];
            let ab = (a * b) as i32;

            // 90 degrees: a² + b² = c²
            let c2_90 = a2 + b2;
            if sqrset.contains(&c2_90) {
                let mut tri = vec![a as i32, b as i32, (c2_90 as f64).sqrt() as i32];
                tri.sort();
                tri90.insert(format!("{:?}", tri));
            }

            // 60 degrees: a² + b² - ab = c²
            let c2_60 = c2_90 - ab;
            if sqrset.contains(&c2_60) {
                let mut tri = vec![a as i32, b as i32, (c2_60 as f64).sqrt() as i32];
                tri.sort();
                tri60.insert(format!("{:?}", tri));
            }

            // 120 degrees: a² + b² + ab = c²
            let c2_120 = c2_90 + ab;
            if sqrset.contains(&c2_120) {
                let mut tri = vec![a as i32, b as i32, (c2_120 as f64).sqrt() as i32];
                tri.sort();
                tri120.insert(format!("{:?}", tri));
            }
        }
    }

    // Helper to "parse" back to Vec<i32> and sort by the first element
    fn finalize(set: HashSet<String>) -> Vec<Vec<i32>> {
        let mut result: Vec<Vec<i32>> = set
            .into_iter()
            .map(|s| {
                // Simple parser to turn "[a, b, c]" back to Vec<i32>
                s.trim_matches(|c| c == '[' || c == ']')
                    .split(", ")
                    .map(|v| v.parse::<i32>().unwrap())
                    .collect()
            })
            .collect();

        // Sort in full (a list of Vec<i32> orders lexicographically)
        result.sort();
        result
    }

    (finalize(tri90), finalize(tri60), finalize(tri120))
}

fn main() {
    let n = 13;
    println!("Integer triangular triples for sides 1..{}:", n);

    let (r90, r60, r120) = method1(n);
    let results = vec![r90, r60, r120];
    let angles = vec![90, 60, 120];

    for i in 0..3 {
        println!(
            "  {:>3} degrees has {} solutions:\n    {}",
            angles[i],
            results[i].len(),
            format!("[{}]", results[i].iter().map(|v| format!("({}, {}, {})", v[0], v[1], v[2])).collect::<Vec<_>>().join(", "))
        );
    }

    let (_, t60, _) = method1(10000);
    let notsame = t60.iter().filter(|v| v[0] != v[1] || v[1] != v[2]).count();
    println!("Extra credit: {}", notsame);
}
