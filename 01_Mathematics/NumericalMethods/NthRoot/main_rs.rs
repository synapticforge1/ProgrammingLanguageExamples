---
[dependencies]
---
// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct NthRoot;

impl NthRoot {
    /// Returns a closure that calculates the nth root of x.
    /// In Rust, returning nested closures requires moving ownership into the closure.
    fn nth_root(precision: i32) -> impl Fn(f64) -> Box<dyn Fn(f64) -> f64> {
        move |n: f64| {
            Box::new(move |x: f64| {
                let mut a = x / n;
                let mut b: f64;
                let threshold = 1.0 / 10.0f64.powi(precision);

                loop {
                    // Newton's method formula for nth root
                    b = (1.0 / n) * ((n - 1.0) * a + x / a.powf(n - 1.0));

                    if (a - b).abs() < threshold {
                        break;
                    }
                    a = b;
                }
                b
            })
        }
    }

    fn print_nth_root_table(header: &str, inputs: &[(i32, f64, f64)]) {
        println!("{}", header);
        println!("{}", "-".repeat(50));

        for &(precision, n, x) in inputs {
            let root_desc = format!("{} of {} at precision {}", Self::root_name(n), x, precision);

            // Execute the curried function logic
            let calculator = Self::nth_root(precision);
            let n_func = calculator(n);
            let result = n_func(x);

            println!("{:<40} -> {:.*}", root_desc, precision as usize, result);
        }
    }

    fn root_name(n: f64) -> String {
        match n as i32 {
            1 => "identity".to_string(),
            2 => "square root".to_string(),
            3 => "cube root".to_string(),
            _ => format!("{}th root", n),
        }
    }
}

fn main() {
    let inputs = [
        (10, 5.0, 34.0),
        (20, 10.0, 42.0), // Reduced precision slightly for standard f64 limits
        (30, 2.0, 5.0),
    ];

    NthRoot::print_nth_root_table("Nth Root:", &inputs);
}
