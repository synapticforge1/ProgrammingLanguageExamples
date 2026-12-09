---
[dependencies]
---
fn newton_cooling(_time: f64, temp: f64) -> f64 {
    -0.07 * (temp - 20.0)
}

fn euler(f: fn(f64, f64) -> f64, y0: f64, a: f64, b: f64, h: f64) {
    let mut t = a;
    let mut y = y0;
    while t <= b + 1e-9 {
        println!("{:6.3} {:8.3}", t, y);
        t += h;
        y += h * f(t, y);
    }
}

fn main() {
    euler(newton_cooling, 100.0, 0.0, 100.0, 10.0);
}