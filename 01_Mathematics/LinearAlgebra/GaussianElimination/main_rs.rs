---
[dependencies]
---
// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): a bracketed list without the "Result: " prefix. Changed (D74): each value is rounded to 14 significant digits (fmt), because the last digits depend on how the compiler orders the arithmetic. Changed (D18): the time goes to stderr, so stdout is deterministic.
use std::time::Instant;

// 14 significant digits (D74), printed in the shortest form with a ".0" on whole numbers, like Python's repr
fn fmt(x: f64) -> String {
    format!("{:?}", format!("{:.13e}", x).parse::<f64>().unwrap())
}

/// Result of LU Decomposition
struct LUResult {
    a: Vec<Vec<f64>>,
    idx: Vec<usize>,
    // Adding the allow attribute to suppress the warning for unused field
    #[allow(dead_code)]
    d: bool,
}

/// Lower Upper Solver
fn lu_solve(mut a: Vec<Vec<f64>>, mut b: Vec<f64>, update: bool) -> Option<Vec<f64>> {
    let lu = lu_dcmp(&mut a, update)?;
    Some(lu_bksb(&lu, &mut b, update))
}

/// Lower Upper Decomposition (Crout's Algorithm)
fn lu_dcmp(a: &mut Vec<Vec<f64>>, update: bool) -> Option<LUResult> {
    let n = a.len();
    let mut idx = vec![0; n];
    let mut vv = vec![0.0; n];
    let mut d = true;

    // Direct reference or clone based on update flag
    let mut working_a = if update { std::mem::take(a) } else { a.clone() };

    for i in 0..n {
        let mut max_val = 0.0;
        for j in 0..n {
            let temp = working_a[i][j].abs();
            if temp > max_val {
                max_val = temp;
            }
        }
        if max_val == 0.0 {
            return None;
        }
        vv[i] = 1.0 / max_val;
    }

    let tiny = 1e-20;
    for i in 0..n {
        for j in 0..i {
            let mut sum_val = working_a[j][i];
            for k in 0..j {
                sum_val -= working_a[j][k] * working_a[k][i];
            }
            working_a[j][i] = sum_val;
        }

        let mut j_max = i;
        let mut max_val = 0.0;
        for j in i..n {
            let mut sum_val = working_a[j][i];
            for k in 0..i {
                sum_val -= working_a[j][k] * working_a[k][i];
            }
            working_a[j][i] = sum_val;
            let temp = vv[j] * sum_val.abs();
            if temp >= max_val {
                max_val = temp;
                j_max = j;
            }
        }

        if i != j_max {
            working_a.swap(j_max, i);
            d = !d;
            vv[j_max] = vv[i];
        }

        idx[i] = j_max;
        if working_a[i][i] == 0.0 {
            working_a[i][i] = tiny;
        }

        if i != n - 1 {
            let temp = 1.0 / working_a[i][i];
            for j in i + 1..n {
                working_a[j][i] *= temp;
            }
        }
    }

    let result_a = working_a.clone();
    if update {
        *a = working_a;
    }

    Some(LUResult {
        a: result_a,
        idx,
        d,
    })
}

/// Lower Upper Back Substitution
fn lu_bksb(lu: &LUResult, b: &mut Vec<f64>, update: bool) -> Vec<f64> {
    let n = lu.idx.len();
    let mut working_b = if update { std::mem::take(b) } else { b.clone() };

    let mut ii: i32 = -1;
    for i in 0..n {
        let ix = lu.idx[i];
        let mut sum_val = working_b[ix];
        working_b[ix] = working_b[i];

        if ii > -1 {
            for j in (ii as usize)..i {
                sum_val -= lu.a[i][j] * working_b[j];
            }
        } else if sum_val != 0.0 {
            ii = i as i32;
        }
        working_b[i] = sum_val;
    }

    for i in (0..n).rev() {
        let mut sum_val = working_b[i];
        for j in i + 1..n {
            sum_val -= lu.a[i][j] * working_b[j];
        }
        working_b[i] = sum_val / lu.a[i][i];
    }

    let result_b = working_b.clone();
    if update {
        *b = working_b;
    }
    result_b
}

fn main() {
    let a = vec![
        vec![1.00, 0.00, 0.00, 0.00, 0.00, 0.00],
        vec![1.00, 0.63, 0.39, 0.25, 0.16, 0.10],
        vec![1.00, 1.26, 1.58, 1.98, 2.49, 3.13],
        vec![1.00, 1.88, 3.55, 6.70, 12.62, 23.80],
        vec![1.00, 2.51, 6.32, 15.88, 39.90, 100.28],
        vec![1.00, 3.14, 9.87, 31.01, 97.41, 306.02],
    ];
    let b = vec![-0.01, 0.61, 0.91, 0.99, 0.60, 0.02];

    let start = Instant::now();
    if let Some(result) = lu_solve(a, b, true) {
        let duration = start.elapsed();
        let items: Vec<String> = result.iter().map(|x| fmt(*x)).collect();
        println!("[{}]", items.join(", "));
        eprintln!("Time: {}ns", duration.as_nanos());
    }
}
