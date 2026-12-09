---
[dependencies]
---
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

    println!("Computed e = {}", e);
    println!("Real e     = {}", std::f64::consts::E);
    println!("Error      = {:e}", std::f64::consts::E - e);
    println!("Number of iterations = {}", n);
}