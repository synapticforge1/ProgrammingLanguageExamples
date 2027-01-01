---
[dependencies]
---
// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
use std::time::Instant;

const END: f64 = 10.0;

fn slope(t: f64, y: f64) -> f64 {
    t * y.sqrt()
}

// The textbook form: works for any slope function and keeps every point.
fn general(f: impl Fn(f64, f64) -> f64, steps: usize) -> f64 {
    let h = END / steps as f64;
    let mut ys = Vec::with_capacity(steps + 1);
    let mut y = 1.0;
    ys.push(y);
    for i in 0..steps {
        let t = i as f64 * h;
        let k1 = h * f(t, y);
        let k2 = h * f(t + h / 2.0, y + k1 / 2.0);
        let k3 = h * f(t + h / 2.0, y + k2 / 2.0);
        let k4 = h * f(t + h, y + k3);
        y += (k1 + 2.0 * k2 + 2.0 * k3 + k4) / 6.0;
        ys.push(y);
    }
    ys[steps]
}

// The same method with the slope written into the loop, and only the last point kept.
fn written_out(mut y: f64, steps: usize) -> f64 {
    let h = END / steps as f64;
    let (half, sixth) = (h / 2.0, h / 6.0);
    for i in 0..steps {
        let t = i as f64 * h;
        let mid = t + half;
        let a = t * y.sqrt();
        let b = mid * (y + half * a).sqrt();
        let c = mid * (y + half * b).sqrt();
        let d = (t + h) * (y + h * c).sqrt();
        y += sixth * (a + 2.0 * (b + c) + d);
    }
    y
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
fn extrapolation(f: impl Fn(f64, f64) -> f64, steps: usize) -> f64 {
    let h = END / steps as f64;
    let mut y = 1.0;
    let mut table = [0.0; 7];
    for i in 0..steps {
        let t = i as f64 * h;
        let first = f(t, y);
        for k in 0..table.len() {
            let parts = 2 * (k + 1);
            let part = h / parts as f64;
            let (mut before, mut now) = (y, y + part * first);
            for s in 1..parts {
                (before, now) = (now, before + 2.0 * part * f(t + s as f64 * part, now));
            }
            table[k] = (before + now + part * f(t + h, now)) / 2.0;
            for j in (0..k).rev() {
                let ratio = parts as f64 / (2 * (j + 1)) as f64;
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1.0);
            }
        }
        y = table[0];
    }
    y
}

// Finishes one start value before it begins the next.
fn one_by_one(ys: &mut [f64], steps: usize) {
    for y in ys {
        *y = written_out(*y, steps);
    }
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so the compiler
// turns the inner loop into vector instructions.
fn side_by_side(ys: &mut [f64], steps: usize) {
    let h = END / steps as f64;
    let (half, sixth) = (h / 2.0, h / 6.0);
    for step in 0..steps {
        let t = step as f64 * h;
        let (mid, end) = (t + half, t + h);
        for y in ys.iter_mut() {
            let a = t * y.sqrt();
            let b = mid * (*y + half * a).sqrt();
            let c = mid * (*y + half * b).sqrt();
            let d = end * (*y + h * c).sqrt();
            *y += sixth * (a + 2.0 * (b + c) + d);
        }
    }
}

fn report_one(name: &str, steps: usize, solve: impl Fn(usize) -> f64) {
    let start = Instant::now();
    let y = solve(steps);
    let ms = start.elapsed().as_secs_f64() * 1000.0;
    // Neighbouring floats near 676 are 2^-43 apart, so this is a whole number.
    let units = ((y - 676.0) * 2f64.powi(43)) as i64;
    println!("One start value, {name}, {steps} steps: y(10) = {y:.6}, off by {units} units in the last place");
    eprintln!("One start value, {name}, {steps} steps: {ms:.3} ms");
}

fn report_many(name: &str, steps: usize, solve: fn(&mut [f64], usize)) {
    let mut ys: Vec<f64> = (0..1000).map(|i| 1.0 + i as f64 / 100.0).collect();
    let start = Instant::now();
    solve(&mut ys, steps);
    let ms = start.elapsed().as_secs_f64() * 1000.0;
    let total: f64 = ys.iter().sum();
    println!("{} start values, {name}, {steps} steps: sum of y(10) = {total:.6}", ys.len());
    eprintln!("{} start values, {name}, {steps} steps: {ms:.3} ms", ys.len());
}

fn main() {
    report_one("general", 1000000, |steps| general(slope, steps));
    report_one("written out", 1000000, |steps| written_out(1.0, steps));
    report_one("extrapolation", 10, |steps| extrapolation(slope, steps));
    report_many("one by one", 1000, one_by_one);
    report_many("side by side", 1000, side_by_side);
}
