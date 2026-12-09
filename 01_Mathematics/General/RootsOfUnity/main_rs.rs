---
[dependencies]
---
use std::f64::consts::PI;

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
            return self.r.to_string();
        }
        if self.r == 0.0 {
            return format!("{}i", self.i);
        }
        // Handles the formatting for positive/negative imaginary parts
        if self.i < 0.0 {
            return format!("{} - {}i", self.r, self.i.abs());
        }
        format!("{} + {}i", self.r, self.i)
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
    let mut roots = vec![Complex::new(1.0, 0.0)];
    roots.extend(unity_roots(n));

    let output: Vec<String> = roots.iter().map(|c| c.to_string()).collect();
    println!("{}", output.join(", "));
}

fn main() {
    // Porting the loop: for i from 1 to 4
    for i in 1..=4 {
        print_roots(i);
    }
    // Final log for n = 5
    print_roots(5);
}
