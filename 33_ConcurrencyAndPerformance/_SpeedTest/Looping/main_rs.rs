---
[dependencies]
---
use std::fmt::Write;
use std::time::Instant;

fn runner() {
    // 1,000,000 numbers with an average of 6-7 digits plus a space
    // Pre-allocating ~7.8MB prevents resizing pauses.
    let mut output = String::with_capacity(8_000_000);

    for i in 1..=1_000_000 {
        // write! is faster than format! but still does formatting checks
        let _ = write!(output, "{} ", i);
    }
    println!("{}", output);
}

fn main() {
    let start = Instant::now();
    runner();
    println!("Elapsed: {}ms", start.elapsed().as_millis());
}
