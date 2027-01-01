// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Existing Rust version from this collection (written before the 18-language conversion).
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
// Changed (D102): the same three sorts as in the other languages: the built-in one, RADIX_ENGINE and RUST_HYBRID.
use std::time::Instant;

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

fn engine_sort(arr: &mut [i32]) {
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

// The built-in sort for small or already ordered data (judged by three values), the engine for the rest
fn rust_hybrid_sort(arr: &mut [i32]) {
    let n = arr.len();
    if n < 10000 {
        arr.sort_unstable();
        return;
    }
    let (f, m, l) = (arr[0], arr[n / 2], arr[n - 1]);
    if (f <= m && m <= l) || (f >= m && m >= l) {
        arr.sort_unstable();
    } else {
        engine_sort(arr);
    }
}

// Park-Miller "minstd" data, the same in every language: state starts at 1 for each size.
fn minstd_data(size: usize) -> Vec<i32> {
    let mut state: u64 = 1;
    (0..size)
        .map(|_| {
            state = state * 48271 % 2147483647;
            (state % (size as u64 + 1)) as i32
        })
        .collect()
}

fn main() {
    let sizes = [1000, 10000, 100000, 1000000];
    let scenarios = ["ones", "ascending", "random", "descending"];

    eprintln!("{:<20} {:<10} {:<10} {:<10} {:<10}", "Algorithm", "1000", "10000", "100000", "1000000");

    for scene in scenarios {
        eprintln!("\n--- Data: {} ---", scene);
        let mut first: Vec<Vec<i32>> = Vec::new(); // the first algorithm's result for each size
        let mut agree = [true; 4];                 // every result so far sorted and equal to the first

        let names = ["pdq_builtin", "RADIX_ENGINE", "RUST_HYBRID"];
        for name in names {
            eprint!("{:<20}", name);
            for (si, &size) in sizes.iter().enumerate() {
                let mut data: Vec<i32> = match scene {
                    "ones" => vec![1; size],
                    "ascending" => (0..size as i32).collect(),
                    "descending" => (1..=size as i32).rev().collect(),
                    _ => minstd_data(size),
                };

                let start = Instant::now();
                match name {
                    "pdq_builtin" => data.sort_unstable(),
                    "RADIX_ENGINE" => engine_sort(&mut data),
                    _ => rust_hybrid_sort(&mut data),
                }
                let duration = start.elapsed().as_secs_f64();
                eprint!("{:<11.4}", duration);

                let mut good = data.windows(2).all(|w| w[0] <= w[1]);
                if name == names[0] {
                    first.push(data);
                } else {
                    good = good && data == first[si];
                }
                if !good {
                    agree[si] = false;
                }
            }
            eprintln!();
        }

        for (si, &size) in sizes.iter().enumerate() {
            if !agree[si] {
                println!("MISMATCH in {} {}", scene, size);
                std::process::exit(1);
            }
            let r = &first[si];
            let sum: i64 = r.iter().map(|&v| v as i64).sum();
            println!("{:<10} {:>7}: sorted, sum {}, min {}, max {}", scene, size, sum, r[0], r[size - 1]);
        }
    }
    println!("All sorts agree.");
}