---
[dependencies]
---
// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): only the "Computed e" and "Real e" lines. Changed (D74): both values are rounded to 14 significant digits (fmt), because the last digits depend on the algorithm and the language.
// 14 significant digits (D74), printed in the shortest form like Python's repr
fn fmt(x: f64) -> String {
    format!("{:?}", format!("{:.13e}", x).parse::<f64>().unwrap())
}

fn main() {
    let mut e0: f64 = 0.0;
    let mut e: f64 = 2.0;
    let mut n: i32 = 0;
    let mut fact: f64 = 1.0;

    while e - e0 > 1e-15 {
        e0 = e;
        n += 1;
        fact *= 2.0 * (n as f64) * (2.0 * (n as f64) + 1.0);
        e += (2.0 * (n as f64) + 2.0) / fact;
    }

    println!("Computed e = {}", fmt(e));
    println!("Real e = {}", fmt(std::f64::consts::E));
}
