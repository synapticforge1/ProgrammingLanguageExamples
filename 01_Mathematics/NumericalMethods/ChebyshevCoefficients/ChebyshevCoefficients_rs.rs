use std::f64::consts::PI;

fn test_func(x: f64) -> f64 {
    x.cos()
}

fn mapper(x: f64, min_x: f64, max_x: f64, min_to: f64, max_to: f64) -> f64 {
    (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to
}

fn cheb_coef(func: fn(f64) -> f64, n: usize, min: f64, max: f64) -> Vec<f64> {
    let mut coef = vec![0.0; n];
    for i in 0..n {
        let f = func(mapper((PI * (i as f64 + 0.5) / n as f64).cos(), -1.0, 1.0, min, max)) * 2.0 / n as f64;
        for j in 0..n {
            coef[j] += f * (PI * j as f64 * (i as f64 + 0.5) / n as f64).cos();
        }
    }
    coef
}

fn cheb_approx(x: f64, n: usize, min: f64, max: f64, coef: &[f64]) -> f64 {
    let mut a = 1.0;
    let mut b = mapper(x, min, max, -1.0, 1.0);
    #[allow(unused_assignments)]
    let mut c = f64::NAN;
    let mut res = coef[0] / 2.0 + coef[1] * b;
    let x = 2.0 * b;
    let mut i = 2;
    while i < n {
        c = x * b - a;
        res += coef[i] * c;
        a = b;
        b = c;
        i += 1;
    }
    res
}

fn main() {
    let n = 10;
    let min = 0.0;
    let max = 1.0;
    let c = cheb_coef(test_func, n, min, max);
    println!("Coefficients:");
    for coef in &c {
        println!("\t{}", coef);
    }
    println!("\n\nApproximation:\n\t x \t func(x) \t approx \t diff");
    for i in 0..20 {
        let x = mapper(i as f64, 0.0, 20.0, min, max);
        let f = test_func(x);
        let approx = cheb_approx(x, n, min, max, &c);
        println!("\t{:.3} \t{:10.10} \t{:10.10} \t{:4.2e}", x, f, approx, approx - f);
    }
}