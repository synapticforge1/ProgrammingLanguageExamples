---
[dependencies]
---
// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D29): random numbers come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs, instead of the rand crate.
// Changed (D29): a coordinate is the integer u = 2 * state - 2147483647 (x = u / 2147483647, between -1 and 1) and the test is u * u + v * v < 2147483647^2 instead of hypot(x, y) < 1, so no rounding decides a throw.
// Changed: the last run has 10,000,000 throws instead of 100,000,000, so that slower languages finish too; every estimate prints with 7 decimals, which is exact for these counts.
const M: i64 = 2147483647;

/// The next coordinate between -M and M (that is, between -1.0 and 1.0 in units of M)
fn coordinate(state: &mut i64) -> i64 {
    *state = *state * 48271 % M;
    2 * *state - M
}

/// Estimates Pi using the Monte Carlo method for a given number of throws
fn estimate_pi(throws: usize, state: &mut i64) -> f64 {
    let hits = (0..throws)
        .filter(|_| {
            // Generate coordinates between -1.0 and 1.0 (in units of M)
            let x = coordinate(state);
            let y = coordinate(state);
            x * x + y * y < M * M
        })
        .count();

    4.0 * (hits as f64) / (throws as f64)
}

fn main() {
    let throw_counts = [1_000, 1_000_000, 10_000_000];
    let mut state = 1;

    for &throws in &throw_counts {
        println!("{:.7}", estimate_pi(throws, &mut state));
    }
}
