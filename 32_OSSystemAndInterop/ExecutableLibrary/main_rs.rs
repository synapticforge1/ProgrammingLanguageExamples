// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Written for this collection from the task description (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
use std::collections::HashMap;

// ---- the library ----
fn hailstone(mut n: u64) -> Vec<u64> {
    let mut seq = vec![n];
    while n > 1 {
        n = if n & 1 == 1 { 3 * n + 1 } else { n / 2 };
        seq.push(n);
    }
    seq
}

// The library's own demo.
fn library_main() {
    let h = hailstone(27);
    println!(
        "hailstone(27) has {} elements, starts with {:?} and ends with {:?}.",
        h.len(),
        &h[..4],
        &h[h.len() - 4..]
    );
    let (len, n) = (1..100_000u64)
        .map(|i| (hailstone(i).len(), i))
        .max()
        .unwrap();
    println!("Maximum length {} was found for hailstone({}) for numbers <100,000", len, n);
}

// ---- the client ----
fn main() {
    library_main();

    let upto = 100_000u64;
    let mut freq: HashMap<usize, u32> = HashMap::new();
    for n in 1..upto {
        *freq.entry(hailstone(n).len()).or_insert(0) += 1;
    }
    let (hlen, count) = freq.iter().max_by_key(|&(_, &c)| c).unwrap();
    println!(
        "The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<{}, is {}. It occurs {} times.",
        upto, hlen, count
    );
}
