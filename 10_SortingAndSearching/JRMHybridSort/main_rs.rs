---
[dependencies]
rand = "0.8"
---
use std::time::Instant;
use rand::Rng;

fn radix_sort(arr: &mut [i32], max: i32) {
    let n = arr.len();
    let mut exp = 1;
    let mut output = vec![0; n];

    while max / exp > 0 {
        let mut count = [0; 10];
        for &val in arr.iter() {
            count[((val / exp) % 10) as usize] += 1;
        }
        for i in 1..10 {
            count[i] += count[i - 1];
        }
        for i in (0..n).rev() {
            let digit = ((arr[i] / exp) % 10) as usize;
            output[count[digit] - 1] = arr[i];
            count[digit] -= 1;
        }
        arr.copy_from_slice(&output);
        exp *= 10;
    }
}

fn deno_hybrid_sort(arr: &mut [i32]) {
    let n = arr.len();
    if n <= 32 {
        arr.sort_unstable();
        return;
    }

    // THE UBER-SCAN
    let mut is_sorted = true;
    let mut is_reverse = true;
    let mut all_same = true;
    let mut min = arr[0];
    let mut max = arr[0];

    for i in 1..n {
        let val = arr[i];
        let prev = arr[i - 1];
        if val < prev { is_sorted = false; }
        if val > prev { is_reverse = false; }
        if val != prev { all_same = false; }
        if val < min { min = val; }
        if val > max { max = val; }
    }

    if is_sorted || all_same { return; }
    if is_reverse {
        arr.reverse();
        return;
    }

    let range = max - min;
    // In Rust, Radix is incredibly fast due to LLVM optimizations
    if range < (n as i32) * 10 && min >= 0 {
        radix_sort(arr, max);
    } else {
        arr.sort_unstable(); // Rust's default PDQSort
    }
}

fn main() {
    let sizes = [1000, 10000, 100000, 1000000];
    let scenarios = ["ones", "ascending", "random", "descending"];

    println!("{:<20} {:<10} {:<10} {:<10} {:<10}", "Algorithm", "1000", "10000", "100000", "1000000");

    for scene in scenarios {
        println!("\n--- Data: {} ---", scene);

        let names = ["pdq_builtin", "DENO_HYBRID"];
        for name in names {
            print!("{:<20}", name);
            for &size in &sizes {
                let mut data: Vec<i32> = match scene {
                    "ones" => vec![1; size],
                    "ascending" => (0..size as i32).collect(),
                    "descending" => (0..size as i32).rev().collect(),
                    _ => {
                        let mut rng = rand::thread_rng();
                        (0..size).map(|_| rng.gen_range(0..size as i32)).collect()
                    }
                };

                let start = Instant::now();
                if name == "pdq_builtin" {
                    data.sort_unstable();
                } else {
                    deno_hybrid_sort(&mut data);
                }
                let duration = start.elapsed().as_secs_f64();
                print!("{:<11.4}", duration);
            }
            println!();
        }
    }
}