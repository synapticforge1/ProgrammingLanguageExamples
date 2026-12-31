---
[dependencies]
---
// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D29): the numbers come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647, one sequence through all five sizes) instead of a generator seeded with the time.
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
    // Simple pseudo-random generator since Rust doesn't have Math.random() in std
    let mut seed: u64 = 1;

    for i in 1..=5 {
        let size = 10_usize.pow(i);
        let mut n = Vec::with_capacity(size);

        for _ in 0..size {
            // LCG random approximation (0.0 to 1.0)
            seed = seed * 48271 % 2147483647;
            n.push((seed as f64) / 2147483647.0);
        }

        println!("\n##\n## {} numbers\n##", size);

        let (sd1_res, mean1) = sd1(&n);
        println!("  Naive  method: sd: {:.6}, mean: {:.6}", sd1_res, mean1);

        let (sd2_res, mean2) = sd2(&n);
        println!("  Second method: sd: {:.6}, mean: {:.6}", sd2_res, mean2);

        histogram(&n);
    }
}
