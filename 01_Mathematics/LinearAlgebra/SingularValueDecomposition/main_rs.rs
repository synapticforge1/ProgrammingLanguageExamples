---
[dependencies]
nalgebra = "0.33"
---
// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): every value is rounded to 14 significant digits (fmt), because the last digits depend on the math library. Changed: the output follows main_py.py (the standard, D5), with the same second (3 x 2) matrix, and the signs are fixed to one convention so every language agrees: singular values descending, the first component of each column of U larger than 1e-9 in size is positive (the same row of VT flips with it).

use nalgebra::DMatrix;

// 14 significant digits (D74), printed in the shortest form with a ".0" on whole numbers, like Python's repr
fn fmt(x: f64) -> String {
    format!("{:?}", format!("{:.13e}", x).parse::<f64>().unwrap())
}

fn row_text(row: &[f64]) -> String {
    let parts: Vec<String> = row.iter().map(|&x| fmt(x)).collect();
    format!("[{}]", parts.join(", "))
}

fn main() {
    let data: Vec<(usize, usize, Vec<f64>)> = vec![
        (2, 2, vec![3.0, 0.0, 4.0, 5.0]),
        (3, 2, vec![1.0, 2.0, 4.0, 5.0, 5.0, 3.0]),
    ];
    for (idx, (m, n, vals)) in data.iter().enumerate() {
        // matrices are built row by row (nalgebra stores them column-major)
        let a = DMatrix::from_row_slice(*m, *n, vals);

        // SVD, asking for both U and V^T; the library sorts the singular values in descending order
        let svd = a.clone().svd(true, true);
        let mut u = svd.u.unwrap();
        let sigma = svd.singular_values;
        let mut vt = svd.v_t.unwrap();

        // sign convention: the first component of each U column larger than 1e-9 in size is positive
        for k in 0..sigma.len() {
            let first = u.column(k).iter().cloned().find(|x| x.abs() > 1e-9).unwrap_or(0.0);
            if first < 0.0 {
                for i in 0..u.nrows() {
                    u[(i, k)] = -u[(i, k)];
                }
                for j in 0..vt.ncols() {
                    vt[(k, j)] = -vt[(k, j)];
                }
            }
        }

        if idx > 0 {
            println!();
        }
        println!("A ({} x {}):", m, n);
        for row in a.row_iter() {
            let r: Vec<f64> = row.iter().cloned().collect();
            println!("{}", row_text(&r));
        }
        println!("\nU Factor:");
        for row in u.row_iter() {
            let r: Vec<f64> = row.iter().cloned().collect();
            println!("{}", row_text(&r));
        }
        println!("\nSingular Values:");
        let s: Vec<f64> = sigma.iter().cloned().collect();
        println!("{}", row_text(&s));
        println!("\nVT Factor:");
        for row in vt.row_iter() {
            let r: Vec<f64> = row.iter().cloned().collect();
            println!("{}", row_text(&r));
        }

        // U * Sigma * VT must reproduce A
        let mut us = u.clone();
        for k in 0..sigma.len() {
            for i in 0..us.nrows() {
                us[(i, k)] *= sigma[k];
            }
        }
        let err = (&us * &vt - &a).abs().max();
        println!("\nU * Sigma * VT reproduces A: {}", if err < 1e-12 { "yes" } else { "no" });
    }
}
