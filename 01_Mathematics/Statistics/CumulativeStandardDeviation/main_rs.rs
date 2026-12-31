---
[dependencies]
---
// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: a whole result keeps its ".0", as main_py.py prints it (the standard, D5). Changed (D74): the result is rounded to 14 significant digits (fmt), because the last digits depend on the formula and on fused multiply-add (ARM, RISC-V).
struct SdState {
    sum: f64,
    sum2: f64,
    n: u32,
}

static mut SD_STATE: SdState = SdState {
    sum: 0.0,
    sum2: 0.0,
    n: 0,
};

fn sd(x: f64) -> f64 {
    unsafe {
        SD_STATE.sum += x;
        SD_STATE.sum2 += x * x;
        SD_STATE.n += 1;

        let sum = SD_STATE.sum;
        let sum2 = SD_STATE.sum2;
        let n = SD_STATE.n as f64;

        (sum2 / n - sum * sum / n / n).sqrt()
    }
}

// 14 significant digits (D74), printed in the shortest form with a ".0" on whole numbers, like Python's repr
fn fmt(x: f64) -> String {
    format!("{:?}", format!("{:.13e}", x).parse::<f64>().unwrap())
}

fn main() {
    let values = [2.0, 4.0, 4.0, 4.0, 5.0, 5.0, 7.0, 9.0];
    for &value in &values {
        println!("{}, {}", value, fmt(sd(value)));
    }
}