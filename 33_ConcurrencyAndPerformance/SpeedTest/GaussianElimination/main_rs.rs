---
[dependencies]
---
// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
use std::array::from_fn;
use std::time::Instant;

// n rows of n + 1 numbers, one after another.
struct Equations {
    n: usize,
    width: usize,
    numbers: Vec<f64>,
}

impl Equations {
    // Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
    fn new(n: usize) -> Self {
        let mut numbers = Vec::with_capacity(n * (n + 1));
        let mut seed = 1i64;
        for _ in 0..n {
            let mut total = 0;
            for j in 0..n {
                seed = seed * 48271 % 2147483647;
                let number = seed % 2001 - 1000;
                numbers.push(number as f64);
                total += number * (j as i64 % 10 + 1);
            }
            numbers.push(total as f64);
        }
        Self { n, width: n + 1, numbers }
    }

    fn row(&self, i: usize) -> &[f64] {
        &self.numbers[i * self.width..][..self.width]
    }

    // Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
    fn pivot(&mut self, k: usize, from: usize) {
        let mut best = k;
        for i in k + 1..self.n {
            if self.row(i)[k].abs() > self.row(best)[k].abs() {
                best = i;
            }
        }
        if best != k {
            let (above, below) = self.numbers.split_at_mut(best * self.width);
            above[k * self.width..][from..self.width].swap_with_slice(&mut below[from..self.width]);
        }
    }

    // Finds the answers from the last one to the first.
    fn answers(&self) -> Vec<f64> {
        let mut x = vec![0.0; self.n];
        for i in (0..self.n).rev() {
            let row = self.row(i);
            let mut rest = row[self.n];
            for j in i + 1..self.n {
                rest -= row[j] * x[j];
            }
            x[i] = rest / row[i];
        }
        x
    }
}

// row -= factor * top
fn subtract(row: &mut [f64], top: &[f64], factor: f64) {
    for (number, t) in row.iter_mut().zip(top) {
        *number -= factor * t;
    }
}

// Clears one column at a time.
fn row_by_row(e: &mut Equations) {
    for k in 0..e.n {
        e.pivot(k, k);
        let (above, below) = e.numbers.split_at_mut((k + 1) * e.width);
        let top = &above[k * e.width..];
        for row in below.chunks_exact_mut(e.width) {
            let factor = row[k] / top[k];
            subtract(&mut row[k + 1..], &top[k + 1..], factor);
        }
    }
}

// row -= the sum of eight factors, each times its own row. All rows are equally long.
fn subtract_eight(row: &mut [f64], tops: [&[f64]; 8], f: [f64; 8]) {
    let length = row.len();
    let tops = tops.map(|top| &top[..length]);
    for j in 0..length {
        let mut number = row[j];
        for m in 0..8 {
            number -= f[m] * tops[m][j];
        }
        row[j] = number;
    }
}

// Clears eight columns at a time.
fn eight_columns(e: &mut Equations) {
    let (n, w) = (e.n, e.width);
    for first in (0..n).step_by(8) {
        let last = (first + 8).min(n);
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for k in first..last {
            e.pivot(k, first);
            let (above, below) = e.numbers.split_at_mut((k + 1) * w);
            let top = &above[k * w..];
            for row in below.chunks_exact_mut(w) {
                let factor = row[k] / top[k];
                row[k] = factor;
                subtract(&mut row[k + 1..last], &top[k + 1..last], factor);
            }
        }
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for i in first + 1..last {
            let (above, below) = e.numbers.split_at_mut(i * w);
            for k in first..i {
                let factor = below[k];
                subtract(&mut below[last..w], &above[k * w..][last..w], factor);
            }
        }
        let (above, below) = e.numbers.split_at_mut(last * w);
        for row in below.chunks_exact_mut(w) {
            let (factors, rest) = row.split_at_mut(last);
            subtract_eight(rest, from_fn(|m| &above[(first + m) * w..][last..w]), from_fn(|m| factors[first + m]));
        }
    }
}

fn report(name: &str, n: usize, eliminate: fn(&mut Equations)) {
    let mut e = Equations::new(n);
    let start = Instant::now();
    eliminate(&mut e);
    let x = e.answers();
    let ms = start.elapsed().as_secs_f64() * 1000.0;
    let total: f64 = x.iter().sum();
    let worst = x.iter().enumerate().map(|(i, x)| (x - (i % 10 + 1) as f64).abs()).fold(0.0, f64::max);
    let verdict = if worst < 1e-9 { "below" } else { "NOT below" };
    println!("{name}, {n} equations: sum of the answers = {total:.6}, largest error {verdict} 0.000000001");
    eprintln!("{name}, {n} equations: {ms:.3} ms");
}

fn main() {
    report("Row by row", 500, row_by_row);
    report("Fastest form", 500, eight_columns);
}
