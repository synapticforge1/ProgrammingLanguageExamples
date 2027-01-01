#! rsxtk csrun
---
[dependencies]
rayon = "1.5"
---

// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Existing Rust version from this collection (written before the 18-language conversion).

// this script must be run with `rsxtk csrun` for the 
// rayon parallelism to work correctly

use rayon::prelude::*;
use std::time::Instant;

fn calc_n(n: i64) {
    let t1 = Instant::now();
    let max_a1 = n / 8;

    if max_a1 == 0 {
        println!("n = {}, ans = 0", n);
        eprintln!("cost = {:.6}s", t1.elapsed().as_secs_f64());
        return;
    }

    // Parallelize the outermost loop to utilize all CPU cores
    let total_ans: i64 = (1..=max_a1)
        .into_par_iter()
        .map(|a1| {
            let mut partial_ans: i64 = 0;
            let r1 = n - a1;
            
            for a2 in a1..=(r1 / 7) {
                let r2 = r1 - a2;
                let x2 = a1 ^ a2; // Partial XOR sum
                
                for a3 in a2..=(r2 / 6) {
                    let r3 = r2 - a3;
                    let x3 = x2 ^ a3;
                    
                    for a4 in a3..=(r3 / 5) {
                        let r4 = r3 - a4;
                        let x4 = x3 ^ a4;
                        
                        for a5 in a4..=(r4 / 4) {
                            let r5 = r4 - a5;
                            let x5 = x4 ^ a5;
                            
                            for a6 in a5..=(r5 / 3) {
                                let r6 = r5 - a6;
                                let x6 = x5 ^ a6;
                                
                                for a7 in a6..=(r6 / 2) {
                                    // a8 is the remainder of the sum
                                    let a8 = r6 - a7;
                                    // Only 2 XOR operations remain for the deepest loop
                                    partial_ans += x6 ^ a7 ^ a8;
                                }
                            }
                        }
                    }
                }
            }
            partial_ans
        })
        .sum();

    println!("n = {}, ans = {}", n, total_ans);
    eprintln!("n = {}, cost = {:.6}s", n, t1.elapsed().as_secs_f64());
}

fn main() {
    // Values higher than 500 will still take time due to O(n^7) complexity,
    // but this version is significantly faster than the original.
    let test_values = [100, 160, 300, 400, 500, 600];
    
    for &n in &test_values {
        calc_n(n);
    }
}