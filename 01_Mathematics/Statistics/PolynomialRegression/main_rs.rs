---
[dependencies]
nalgebra = "0.32"
---
// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use nalgebra::{DMatrix, DVector};

fn main() {
    let x_vals: Vec<f64> = vec![0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0];
    let y_vals: Vec<f64> = vec![1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0];

    let rows = x_vals.len();
    let order = 2;
    let a = DMatrix::from_fn(rows, order + 1, |r, c| x_vals[r].powi(c as i32));
    let b = DVector::from_vec(y_vals);

    let lstsq = a.svd(true, true).solve(&b, 1e-9).expect("SVD solve failed");
    let mut coeffs: Vec<f64> = lstsq.iter().cloned().collect();
    coeffs.reverse();

    let formatted_coeffs: Vec<String> = coeffs.iter().map(|c| format!("{:.1}", c)).collect();
    
    // Added the prefix string here
    println!("Coefficients (High to Low): [{}]", formatted_coeffs.join(", "));
    println!("Equation: {:.1}x^2 + {:.1}x + {:.1}", coeffs[0], coeffs[1], coeffs[2]);
}