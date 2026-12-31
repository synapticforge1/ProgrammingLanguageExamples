---
[dependencies]
---
// Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): the last column was approx - f in the %.2e form; it now checks |approx - f| < 1e-12, because the digits of the difference (up to 4.7e-13) depend on the rounding of the math library.
use std::f64::consts::PI;

fn test_func(x: f64) -> f64 {
    x.cos()
}

fn mapper(x: f64, min_x: f64, max_x: f64, min_to: f64, max_to: f64) -> f64 {
    (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to
}

fn cheb_coef(n: usize, min: f64, max: f64) -> Vec<f64> {
    let mut coef = vec![0.0; n];
    for i in 0..n {
        let node = (PI * (i as f64 + 0.5) / n as f64).cos();
        let f = test_func(mapper(node, -1.0, 1.0, min, max)) * 2.0 / n as f64;
        for j in 0..n {
            coef[j] += f * (PI * j as f64 * (i as f64 + 0.5) / n as f64).cos();
        }
    }
    coef
}

fn cheb_approx(x: f64, n: usize, min: f64, max: f64, coef: &[f64]) -> f64 {
    let x_mapped = mapper(x, min, max, -1.0, 1.0);
    if n == 0 {
        return 0.0;
    }
    if n == 1 {
        return coef[0] / 2.0;
    }

    let mut p0 = 1.0;
    let mut p1 = x_mapped;
    let mut res = (coef[0] / 2.0) + (coef[1] * p1);

    let two_x = 2.0 * x_mapped;
    for i in 2..n {
        let p2 = two_x * p1 - p0;
        res += coef[i] * p2;
        p0 = p1;
        p1 = p2;
    }
    res
}

fn main() {
    let (n, min, max) = (10, 0.0, 1.0);
    let c = cheb_coef(n, min, max);

    println!("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12");
    for i in 0..=20 {
        let x = mapper(i as f64, 0.0, 20.0, min, max);
        let (f, approx) = (test_func(x), cheb_approx(x, n, min, max, &c));
        println!(
            "\t{:.3} \t{:.10} \t{:.10} \t{}",
            x,
            f,
            approx,
            if (approx - f).abs() < 1e-12 { "yes" } else { "no" }
        );
    }
}
