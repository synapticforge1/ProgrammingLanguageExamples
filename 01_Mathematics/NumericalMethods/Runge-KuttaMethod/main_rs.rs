---
[dependencies]
---
// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the lines print like main_py.py's (the standard, D5): no space after "=" and "error:", a plus sign, and e-07 instead of e-7.
fn rk4<F>(f: F, x0: f64, y0: f64, x1: f64, n: usize) -> (Vec<f64>, Vec<f64>)
where
    F: Fn(f64, f64) -> f64,
{
    let mut vx = vec![0.0; n + 1];
    let mut vy = vec![0.0; n + 1];
    let h = (x1 - x0) / n as f64;

    let mut x = x0;
    let mut y = y0;
    vx[0] = x;
    vy[0] = y;

    for i in 1..=n {
        let k1 = h * f(x, y);
        let k2 = h * f(x + 0.5 * h, y + 0.5 * k1);
        let k3 = h * f(x + 0.5 * h, y + 0.5 * k2);
        let k4 = h * f(x + h, y + k3);

        x = x0 + i as f64 * h;
        y = y + (k1 + 2.0 * k2 + 2.0 * k3 + k4) / 6.0;

        vx[i] = x;
        vy[i] = y;
    }

    (vx, vy)
}

fn f(x: f64, y: f64) -> f64 {
    x * y.sqrt()
}

// "{:+.4e}" with two exponent digits, as Python writes it: e-07, not e-7
fn exponential(x: f64) -> String {
    let s = format!("{:+.4e}", x);
    let (digits, exponent) = s.split_once('e').unwrap();
    format!("{}e{:+03}", digits, exponent.parse::<i32>().unwrap())
}

fn main() {
    let x0 = 0.0;
    let y0 = 1.0;
    let x1 = 10.0;
    let n = 100;

    let (vx, vy) = rk4(f, x0, y0, x1, n);

    for i in (0..vx.len()).step_by(10) {
        // Exact solution for this ODE: y(x) = (4 + x^2)^2 / 16
        let exact = (4.0 + vx[i] * vx[i]).powi(2) / 16.0;
        let relative_error = vy[i] - exact;

        println!(
            "y({:>4.1}) ={:>10.5} (relative error:{:>12})",
            vx[i], vy[i], exponential(relative_error)
        );
    }
}
