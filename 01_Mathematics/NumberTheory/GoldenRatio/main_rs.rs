---
[dependencies]
---
fn main() {
    let mut old_phi: f64 = 1.0;
    let mut phi: f64;
    let mut iters = 0;
    let limit: f64 = 1e-5;
    loop {
        phi = 1.0 + 1.0 / old_phi;
        iters += 1;
        if (phi - old_phi).abs() <= limit {
            break;
        }
        old_phi = phi;
    }

    println!("Final value of phi : {}", phi);
    let actual_phi = (1.0 + 5.0_f64.sqrt()) / 2.0;
    println!("Number of iterations : {}", iters);
    println!("Error (approx) : {:e}", phi - actual_phi);
}
