#! rsxtk csrun
---
[dependencies]
rayon = "1.8"
---
// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

// Parallel calculations using Rayon is not compatible
// with rsxtk's single-threaded runtime. This example
// should be run with `rsxtk csrun` for it to work correctly.

use rayon::prelude::*;

fn lowest_factor(n: u64, start: u64) -> u64 {
    if n % 2 == 0 { return 2; }
    let search_max = (n as f64).sqrt() as u64 + 1;
    for i in (start..search_max).step_by(2) {
        if n % i == 0 { return i; }
    }
    n
}

fn prime_factors(mut n: u64, mut lowest: u64) -> Vec<u64> {
    let mut pf = Vec::new();
    while n > 1 {
        pf.push(lowest);
        n /= lowest;
        lowest = lowest_factor(n, lowest.max(3));
    }
    pf
}

fn main() {
    let numbers: Vec<u64> = vec![
        112272537195293,
        112582718962171,
        112272537095293,
        115280098190773,
        115797840077099,
        1099726829285419,
    ];

    println!("For these numbers:");
    for n in &numbers { println!("{}", n); }

    // Parallel step: find the lowest factor for each
    let factors: Vec<u64> = numbers
        .par_iter()
        .map(|&n| lowest_factor(n, 3))
        .collect();

    // Find the max (lowest_factor, number) pair
    let (max_low_factor, target_number) = factors.iter()
        .zip(numbers.iter())
        .max_by_key(|&(low, _num)| low)
        .map(|(&l, &n)| (l, n))
        .unwrap();

    let all_factors = prime_factors(target_number, max_low_factor);

    println!("The one with the largest minimum prime factor is {}:", target_number);
    println!("All its prime factors in order are: {:?}", all_factors);
}