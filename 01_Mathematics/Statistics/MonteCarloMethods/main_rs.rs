---
[dependencies]
rand = "0.10.0-rc.7"
---
use rand::Rng;

/// Calculates the Euclidean distance from the origin (0,0)
fn hypot(x: f64, y: f64) -> f64 {
    (x * x + y * y).sqrt()
}

/// Estimates Pi using the Monte Carlo method for a given number of throws
fn estimate_pi(throws: usize) -> f64 {
    let mut rng = rand::rng();
    
    let hits = (0..throws)
        .filter(|_| {
            // Generate coordinates between -1.0 and 1.0
            let x = rng.random_range(-1.0..1.0);
            let y = rng.random_range(-1.0..1.0);
            hypot(x, y) < 1.0
        })
        .count();

    4.0 * (hits as f64) / (throws as f64)
}

fn main() {
    let throw_counts = [1_000, 1_000_000, 100_000_000];

    for &throws in &throw_counts {
        println!("{}", estimate_pi(throws));
    }
}