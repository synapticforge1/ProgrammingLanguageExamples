---
[dependencies]
---

fn de_casteljau(c0: f64, c1: f64, c2: f64, t: f64) -> f64 {
    let s = 1.0 - t;
    s * (s * c0 + t * c1) + t * (s * c1 + t * c2)
}

fn x_convex_left_parabola(t: f64) -> f64 { de_casteljau(2.0, -8.0, 2.0, t) }
fn y_convex_right_parabola(t: f64) -> f64 { de_casteljau(1.0, 2.0, 3.0, t) }
fn implicit_equation(x: f64, y: f64) -> f64 { 5.0 * x.powi(2) + y - 5.0 }

fn f(t: f64) -> f64 {
    implicit_equation(x_convex_left_parabola(t), y_convex_right_parabola(t)) + t
}

fn aitken<F>(func: F, p0: f64) -> f64 
where F: Fn(f64) -> f64 {
    let p1 = func(p0);
    let p2 = func(p1);
    p0 - (p1 - p0).powi(2) / (p2 - 2.0 * p1 + p0)
}

fn steffensen_aitken<F>(func: F, pinit: f64, tol: f64, maxiter: usize) -> f64 
where F: Fn(f64) -> f64 {
    let mut p0 = pinit;
    let mut p = aitken(&func, p0);
    let mut iter = 1;
    
    while (p - p0).abs() > tol && iter < maxiter {
        p0 = p;
        p = aitken(&func, p0);
        iter += 1;
    }
    
    if (p - p0).abs() > tol { std::f64::NAN } else { p }
}

fn test_steffensen(tol: f64, iters: usize, stepsize: f64) {
    let mut t0 = 0.0;
    while t0 <= 1.05 { // Using 1.05 to account for float precision
        print!("t0 = {:.1} : ", t0);
        let t = steffensen_aitken(f, t0, tol, iters);
        
        if t.is_nan() {
            println!("no answer");
        } else {
            let x = x_convex_left_parabola(t);
            let y = y_convex_right_parabola(t);
            if implicit_equation(x, y).abs() <= tol {
                println!("intersection at ({}, {})", x, y);
            } else {
                println!("spurious solution");
            }
        }
        t0 += stepsize;
    }
}

fn main() {
    test_steffensen(0.00000001, 1000, 0.1);
}