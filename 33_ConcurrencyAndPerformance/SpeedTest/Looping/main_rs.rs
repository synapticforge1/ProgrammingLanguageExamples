---
[dependencies]
---
// Original benchmark from this collection (not a Rosetta Code task): Looping
// Existing Rust version from this collection (written before the 18-language conversion).
use std::fmt::Write;
use std::time::Instant;

fn runner() -> String {
    // 1,000,000 numbers with an average of 6-7 digits plus a space
    // Pre-allocating ~7.8MB prevents resizing pauses.
    let mut output = String::with_capacity(8_000_000);

    for i in 1..=1_000_000 {
        // write! is faster than format! but still does formatting checks
        let _ = write!(output, "{} ", i);
    }
    output
}

fn main() {
    let start = Instant::now();
    let output = runner();
    let elapsed = start.elapsed();

    // The string itself is not printed (about 6.9 MB); a summary read back from it is.
    println!("Built a string of {} numbers: {} characters", output.matches(' ').count(), output.len());
    println!("Last number: {}", output.split_whitespace().last().unwrap());

    eprintln!("{:.6} milli-s", elapsed.as_secs_f64() * 1000.0);
}
