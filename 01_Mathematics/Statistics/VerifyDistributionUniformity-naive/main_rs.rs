---
[dependencies]
---
// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D29): the dice come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs, instead of the rand crate.
// Changed: the table has the columns of main_py.py (right-aligned numbers, no spaces at the line ends).
// Changed: `gen` is written `r#gen`, because Rust 2024 reserves the word.
use std::collections::BTreeMap;
use std::sync::atomic::{AtomicI64, Ordering};

const M: i64 = 2147483647;
static STATE: AtomicI64 = AtomicI64::new(1);

fn get_random_int(max: i32) -> i32 {
    let state = STATE.load(Ordering::Relaxed) * 48271 % M;
    STATE.store(state, Ordering::Relaxed);
    (state * i64::from(max) / M) as i32
}

fn dice5() -> i32 {
    1 + get_random_int(5)
}

// Note (Rust 2024): `gen` is a reserved word since this edition, so the parameter is written `r#gen`.
fn check_dist<F>(r#gen: F, n_repeats: i32, tolerance: f64)
where
    F: Fn() -> i32,
{
    // BTreeMap keeps keys sorted, replacing the need to sort at the end
    let mut occurs: BTreeMap<i32, i32> = BTreeMap::new();

    for _ in 0..n_repeats {
        let d = r#gen();
        *occurs.entry(d).or_insert(0) += 1;
    }

    let num_outcomes = occurs.len() as i32;
    let expected = n_repeats / num_outcomes;
    let max_error = (expected as f64 * tolerance / 100.0).floor() as i32;

    println!("Repetitions = {}, Expected = {}", n_repeats, expected);
    println!("Tolerance = {}%, Max Error = {}\n", tolerance, max_error);
    println!("Integer   Occurrences   Error  Acceptable");

    let mut all_acceptable = true;

    for (k, v) in &occurs {
        let error = (v - expected).abs();
        let is_ok = error <= max_error;
        if !is_ok {
            all_acceptable = false;
        }

        println!(
            "  {}        {:5}      {:5}     {}",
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
