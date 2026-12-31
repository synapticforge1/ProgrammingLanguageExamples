---
[dependencies]
---
// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::env;

fn nsieve(n: usize) {
    let mut count = 0;
    // Uint8Array(n) equivalent: a vector of bytes initialized to 0
    let mut flags = vec![0u8; n];

    for i in 2..n {
        if flags[i] == 0 {
            count += 1;
            // i << 1 is the same as i * 2
            let mut j = i << 1;
            while j < n {
                flags[j] = 1;
                j += i;
            }
        }
    }

    // Matches the padding: 8 spaces for n and 8 for count
    println!("Primes up to {:>8} {:>8}", n, count);
}

fn main() {
    // Get command line arguments
    let args: Vec<String> = env::args().collect();

    // Parse the first argument, default to 4 if missing or invalid
    let n = args
        .get(1)
        .and_then(|s| s.parse::<usize>().ok())
        .unwrap_or(4);

    for i in 0..3 {
        // Rust's bitwise shift requires a primitive type,
        // n - i must be handled carefully to avoid underflow
        nsieve(10000 << (n - i));
    }
}
