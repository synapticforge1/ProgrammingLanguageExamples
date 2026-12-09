---
[dependencies]
---
// Function to calculate f(x)
fn f(x: f64) -> f64 {
    x * x * x - 3.0 * x * x + 2.0 * x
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
            println!("Root found at {:e}", x);
        } else if (value > 0.0) != sign {
            // We passed a root (sign change detected)
            println!("Root found near {:e}", x);
        }

        // Update our sign for the next iteration
        sign = value > 0.0;

        x += step;
    }
}
