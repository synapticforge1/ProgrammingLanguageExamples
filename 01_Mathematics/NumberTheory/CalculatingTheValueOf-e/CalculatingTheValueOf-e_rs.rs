use std::f64::consts::E;

fn main() {
    let mut e0 = 0.0;
    let mut e = 2.0;
    let mut n = 0;
    let mut fact = 1.0;
    while e - e0 > 1e-15 {
        e0 = e;
        n += 1;
        fact *= 2.0 * n as f64 * (2.0 * n as f64 + 1.0);
        e += (2.0 * n as f64 + 2.0) / fact;
    }
    println!("Computed e = {}", e);
    println!("Real e = {}", E);
    println!("Error = {}", E - e);
    println!("Number of iterations = {}", n);
}