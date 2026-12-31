---
[dependencies]
---
// Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): x is printed with six decimals and a two-digit exponent (exp), not with all its digits.
// Function to calculate f(x)
fn f(x: f64) -> f64 {
    x * x * x - 3.0 * x * x + 2.0 * x
}

// {:.6e} writes 1.000000e0; the shared output has a sign and at least two exponent digits (1.000000e+00)
fn exp(x: f64) -> String {
    let s = format!("{:.6e}", x);
    let (digits, e) = s.split_once('e').unwrap();
    format!("{}e{:+03}", digits, e.parse::<i32>().unwrap())
}

fn main() {
    let step: f64 = 0.001; // Smaller step values produce more accurate results
    let start: f64 = -1.0;
    let stop: f64 = 3.0;

    // Determine initial sign
    let mut sign = f(start) > 0.0;

    let mut x = start;
    while x <= stop {
        let value = f(x);

        if value == 0.0 {
            // We hit a root exactly
            println!("Root found at {}", exp(x));
        } else if (value > 0.0) != sign {
            // We passed a root (sign change detected)
            println!("Root found near {}", exp(x));
        }

        // Update our sign for the next iteration
        sign = value > 0.0;

        x += step;
    }
}
