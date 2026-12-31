---
[dependencies]
---
// Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): a bracketed list that starts with the integer 1 and writes a negative imaginary part as "a + -bi". Changed (D74): each value is rounded to 14 significant digits (fmt), because the last digits depend on the platform's math library.
use std::f64::consts::PI;

// 14 significant digits (D74), printed in the shortest form with a ".0" on whole numbers, like Python's repr
fn fmt(x: f64) -> String {
    format!("{:?}", format!("{:.13e}", x).parse::<f64>().unwrap())
}

struct Complex {
    r: f64,
    i: f64,
}

impl Complex {
    fn new(r: f64, i: f64) -> Self {
        Self { r, i }
    }

    fn to_string(&self) -> String {
        if self.i == 0.0 {
            return fmt(self.r);
        }
        if self.r == 0.0 {
            return format!("{}i", fmt(self.i));
        }
        format!("{} + {}i", fmt(self.r), fmt(self.i))
    }
}

fn unity_roots(n: usize) -> Vec<Complex> {
    if n <= 1 {
        return Vec::new();
    }

    (1..n)
        .map(|k| {
            let angle = (k as f64) * 2.0 * PI / (n as f64);
            let mut r = angle.cos();
            let mut im = angle.sin();

            // Precision cleanup similar to the 1e-6 check in TS
            if r.abs() < 1e-6 {
                r = 0.0;
            }
            if im.abs() < 1e-6 {
                im = 0.0;
            }

            Complex::new(r, im)
        })
        .collect()
}

fn print_roots(n: usize) {
    let mut output: Vec<String> = vec!["1".to_string()];
    output.extend(unity_roots(n).iter().map(|c| c.to_string()));
    println!("[{}]", output.join(", "));
}

fn main() {
    // Porting the loop: for i from 1 to 4
    for i in 1..=4 {
        print_roots(i);
    }
    // Final log for n = 5
    print_roots(5);
}
