---
[dependencies]
---
// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D29): the values come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647, u = state / 2147483647) instead of rand and rand_distr. Box-Muller turns each pair u1, u2 into two values: mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Changed (D74): mean, stddev, max and min print with 9 decimals instead of 4, as in main_py.py; later ones depend on the order of the additions and on the math library. The blank line before "Histogram data:" is gone.
// Native support: none in the standard library; the rand_distr crate has Normal.
use std::f64::consts::PI;

/// The next uniform value; it is never 0, so its logarithm is safe
fn uniform(state: &mut u64) -> f64 {
    *state = *state * 48271 % 2147483647;
    *state as f64 / 2147483647.0
}

fn main() {
    let mean: f64 = 50.0;
    let stddev: f64 = 4.0;
    let size: usize = 100_000;

    // Initialize random number generator
    let mut state: u64 = 1;

    // Generate data
    let mut data: Vec<f64> = Vec::with_capacity(size);
    while data.len() < size {
        let r = stddev * (-2.0 * uniform(&mut state).ln()).sqrt();
        let angle = 2.0 * PI * uniform(&mut state);
        data.push(mean + r * angle.cos());
        data.push(mean + r * angle.sin());
    }

    // Stats calculations
    let sum: f64 = data.iter().sum();
    let mn = sum / size as f64;
    let sum_sq: f64 = data.iter().map(|&x| x * x).sum();
    let sd = ((sum_sq / size as f64) - mn.powi(2)).sqrt();
    
    let max = data.iter().copied().fold(f64::NEG_INFINITY, f64::max);
    let min = data.iter().copied().fold(f64::INFINITY, f64::min);

    println!(
        "Sample mean = {:.9}; Stddev = {:.9}; max = {:.9}; min = {:.9} for {} values",
        mn, sd, max, min, size
    );

    // Histogram calculation
    let bin_count = 50;
    let bin_width = (max - min) / bin_count as f64;
    let mut bins = vec![0; bin_count];

    for &value in &data {
        let mut bin_index = ((value - min) / bin_width).floor() as usize;
        if bin_index >= bin_count {
            bin_index = bin_count - 1;
        }
        bins[bin_index] += 1;
    }

    println!("Histogram data:");
    for (index, &count) in bins.iter().enumerate() {
        let bin_start = min + index as f64 * bin_width;
        let bin_end = bin_start + bin_width;
        println!("Bin {}: [{:.2}, {:.2}] Count: {}", index + 1, bin_start, bin_end, count);
    }
}
