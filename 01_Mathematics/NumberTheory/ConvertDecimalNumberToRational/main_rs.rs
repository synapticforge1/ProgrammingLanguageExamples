---
[dependencies]
---
// Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the tolerance is 0 (was 1.0E-6), so the loop stops only at the exact fraction (4527027/5000000, 259259/500000, 3/4, the task's acceptable output) and not at an approximation such as 37031/71417; Rosetta Code behaviour is the standard.
fn to_fraction(x: f64) -> String {
    if x < 0.0 {
        return format!("-{}", to_fraction(-x));
    }

    const TOLERANCE: f64 = 0.0;
    let mut h1 = 1.0;
    let mut h2 = 0.0;
    let mut k1 = 0.0;
    let mut k2 = 1.0;
    let mut b = x;

    loop {
        let a = b.floor() as i64;
        let aux_h = h1;
        h1 = (a as f64) * h1 + h2;
        h2 = aux_h;
        let aux_k = k1;
        k1 = (a as f64) * k1 + k2;
        k2 = aux_k;

        if b - a as f64 == 0.0 {
            break; // avoid division by zero on exact integers
        }
        b = 1.0 / (b - a as f64);

        if (x - h1 / k1).abs() <= x * TOLERANCE {
            break;
        }
    }

    format!("{}/{}", h1.round() as i64, k1.round() as i64)
}

fn main() {
    let floats = [0.9054054, 0.518518, 0.75];
    for &d in &floats {
        println!("{} {}", d, to_fraction(d));
    }

    let strings = "0.9054054 0.518518 0.75";
    for s in strings.split_whitespace() {
        let d: f64 = s.parse().unwrap();
        println!("{} {}", s, to_fraction(d));
    }
}