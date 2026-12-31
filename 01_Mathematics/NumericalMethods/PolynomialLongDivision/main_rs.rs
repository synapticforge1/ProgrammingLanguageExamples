---
[dependencies]
---
// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): N and D print as whole numbers ({:.0?}).
fn degree(poly: &[f64]) -> i32 {
    for (i, &val) in poly.iter().enumerate().rev() {
        if val != 0.0 {
            return i as i32;
        }
    }
    -1
}

fn poly_div(n: &[f64], d: &[f64]) -> (Vec<f64>, Vec<f64>) {
    let d_d = degree(d);
    if d_d < 0 {
        panic!("Division by zero");
    }

    let mut q = vec![0.0; n.len()];
    let mut r = n.to_vec();
    let mut d_n = degree(&r);

    while d_n >= d_d {
        let mult = r[d_n as usize] / d[d_d as usize];
        q[(d_n - d_d) as usize] = mult;

        for i in 0..=d_d {
            r[(d_n - d_d + i) as usize] -= mult * d[i as usize];
        }
        d_n = degree(&r);
    }

    // Trim trailing zeros to match the behavior of the original slice(0, degree + 1)
    let q_deg = degree(&q);
    let final_q = if q_deg < 0 {
        vec![0.0]
    } else {
        q[0..=(q_deg as usize)].to_vec()
    };

    let final_r = if d_n < 0 {
        vec![0.0]
    } else {
        r[0..=(d_n as usize)].to_vec()
    };

    (final_q, final_r)
}

fn main() {
    println!("POLYNOMIAL LONG DIVISION");

    // N = x^3 - 12x^2 - 42
    let n = vec![-42.0, 0.0, -12.0, 1.0];
    // D = x - 3
    let d = vec![-3.0, 1.0, 0.0, 0.0];

    println!("  {:.0?} / {:.0?} =", n, d);

    let (quotient, remainder) = poly_div(&n, &d);

    println!(" {:?} remainder {:?}", quotient, remainder);
}
