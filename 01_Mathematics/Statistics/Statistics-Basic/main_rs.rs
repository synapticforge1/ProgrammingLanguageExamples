---
[dependencies]
---
fn sd1(numbers: &[f64]) -> (f64, f64) {
    let n = numbers.len() as f64;
    if n > 0.0 {
        let mean = numbers.iter().sum::<f64>() / n;
        let variance = numbers.iter().map(|x| (x - mean).powi(2)).sum::<f64>() / n;
        (variance.sqrt(), mean)
    } else {
        (0.0, 0.0)
    }
}

fn sd2(numbers: &[f64]) -> (f64, f64) {
    let n = numbers.len() as f64;
    if n > 0.0 {
        let mut sx = 0.0;
        let mut sxx = 0.0;
        for &x in numbers {
            sx += x;
            sxx += x * x;
        }
        // Calculation: sqrt((n * Σx² - (Σx)²)) / n
        let sd = (n * sxx - sx * sx).sqrt() / n;
        (sd, sx / n)
    } else {
        (0.0, 0.0)
    }
}

fn histogram(numbers: &[f64]) {
    let mut h = vec![0; 10];
    let max_width = 50;

    for &n in numbers {
        let index = (n * 10.0).floor() as usize;
        if index < 10 {
            h[index] += 1;
        }
    }

    let mx = *h.iter().max().unwrap_or(&1) as f64;
    println!();
    for (i, &count) in h.iter().enumerate() {
        let bar_len = ((count as f64 / mx) * max_width as f64).floor() as usize;
        let bar = "+".repeat(bar_len);
        println!("{:.1}: {}", i as f64 / 10.0, bar);
    }
    println!();
}

fn main() {
    // Note: In a real project, add `rand` to Cargo.toml
    // For this example, we'll simulate the random values
    use std::time::{SystemTime, UNIX_EPOCH};

    // Simple pseudo-random generator since Rust doesn't have Math.random() in std
    let mut seed = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap()
        .as_secs();

    for i in 1..=5 {
        let size = 10_usize.pow(i);
        let mut n = Vec::with_capacity(size);

        for _ in 0..size {
            // LCG random approximation (0.0 to 1.0)
            seed = seed.wrapping_mul(6364136223846793005).wrapping_add(1);
            n.push((seed as f64) / (u64::MAX as f64));
        }

        println!("\n##\n## {} numbers\n##", size);

        let (sd1_res, mean1) = sd1(&n);
        println!("  Naive  method: sd: {:.6}, mean: {:.6}", sd1_res, mean1);

        let (sd2_res, mean2) = sd2(&n);
        println!("  Second method: sd: {:.6}, mean: {:.6}", sd2_res, mean2);

        histogram(&n);
    }
}
