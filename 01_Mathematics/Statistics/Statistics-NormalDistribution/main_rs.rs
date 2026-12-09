---
[dependencies]
rand = "0.8"
rand_distr = "0.4"
---

use rand::thread_rng;
use rand_distr::{Distribution, Normal};

fn main() {
    let mean: f64 = 50.0;
    let stddev: f64 = 4.0;
    let size: usize = 100_000;

    // Initialize random number generator
    let mut rng = thread_rng();
    
    // Normal::new(mean, stddev) returns a Result
    let normal = Normal::new(mean, stddev).expect("Invalid distribution parameters");

    // Generate data
    let data: Vec<f64> = (0..size)
        .map(|_| normal.sample(&mut rng))
        .collect();

    // Stats calculations
    let sum: f64 = data.iter().sum();
    let mn = sum / size as f64;
    let sum_sq: f64 = data.iter().map(|&x| x * x).sum();
    let sd = ((sum_sq / size as f64) - mn.powi(2)).sqrt();
    
    let max = data.iter().copied().fold(f64::NEG_INFINITY, f64::max);
    let min = data.iter().copied().fold(f64::INFINITY, f64::min);

    println!(
        "Sample mean = {:.4}; Stddev = {:.4}; max = {:.4}; min = {:.4} for {} values",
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

    println!("\nHistogram data:");
    for (index, &count) in bins.iter().enumerate() {
        let bin_start = min + index as f64 * bin_width;
        let bin_end = bin_start + bin_width;
        println!("Bin {}: [{:.2}, {:.2}] Count: {}", index + 1, bin_start, bin_end, count);
    }
}