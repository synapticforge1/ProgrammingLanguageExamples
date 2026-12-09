---
[dependencies]
rand = "0.8.5"
---
use rand::Rng;
use std::collections::BTreeMap;

fn get_random_int(max: i32) -> i32 {
    // thread_rng is efficient and cryptographically secure
    rand::thread_rng().gen_range(0..max)
}

fn dice5() -> i32 {
    1 + get_random_int(5)
}

fn check_dist<F>(gen: F, n_repeats: i32, tolerance: f64)
where
    F: Fn() -> i32,
{
    // BTreeMap keeps keys sorted, replacing the need to sort at the end
    let mut occurs: BTreeMap<i32, i32> = BTreeMap::new();

    for _ in 0..n_repeats {
        let d = gen();
        *occurs.entry(d).or_insert(0) += 1;
    }

    let num_outcomes = occurs.len() as i32;
    let expected = n_repeats / num_outcomes;
    let max_error = (expected as f64 * tolerance / 100.0).floor() as i32;

    println!("Repetitions = {}, Expected = {}", n_repeats, expected);
    println!("Tolerance = {}%, Max Error = {}\n", tolerance, max_error);
    println!(
        "{:<10} {:<12} {:<7} {:<10}",
        "Integer", "Occurrences", "Error", "Acceptable"
    );

    let mut all_acceptable = true;

    for (k, v) in &occurs {
        let error = (v - expected).abs();
        let is_ok = error <= max_error;
        if !is_ok {
            all_acceptable = false;
        }

        println!(
            "{:<10} {:<12} {:<7} {:<10}",
            k,
            v,
            error,
            if is_ok { "Yes" } else { "No" }
        );
    }

    println!(
        "\nAcceptable overall: {}",
        if all_acceptable { "Yes" } else { "No" }
    );
}

fn main() {
    check_dist(dice5, 1_000_000, 0.5);
    println!();
    check_dist(dice5, 100_000, 0.5);
}
