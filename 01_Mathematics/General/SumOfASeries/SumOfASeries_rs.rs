fn invsqr(n: f64) -> f64 {
    1.0 / (n * n)
}

fn main() {
    let start = 1;
    let end = 1000;
    let mut sum = 0.0;
    for i in start..=end {
        sum += invsqr(i as f64);
    }
    println!("{:.14}", sum);
}