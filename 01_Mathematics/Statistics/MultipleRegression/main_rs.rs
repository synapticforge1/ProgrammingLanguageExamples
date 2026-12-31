---
[dependencies]
---
// Rosetta Code: Multiple regression - https://rosettacode.org/wiki/Multiple_regression
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): the coefficients print as [b0 b1 b2] with 4 decimals. The inverse of X'X loses digits (condition number about
// 2e6), and which digits differ by algorithm, CPU and library; those shown are the same in all of them.
fn main() {
    let height = vec![
        1.47, 1.50, 1.52, 1.55, 1.57, 1.60, 1.63, 1.65, 1.68, 1.70, 1.73, 1.75, 1.78, 1.80, 1.83,
    ];
    let weight = vec![
        52.21, 53.12, 54.48, 55.84, 57.20, 58.57, 59.93, 61.29, 63.11, 64.47, 66.28, 68.10, 69.92,
        72.19, 74.46,
    ];

    // X matrix: [1.0, h, h^2]
    let x: Vec<Vec<f64>> = height.iter().map(|&h| vec![1.0, h, h * h]).collect();
    // y matrix: [w]
    let y: Vec<Vec<f64>> = weight.into_iter().map(|w| vec![w]).collect();

    let xt = transpose(&x);
    let xtx = matrix_multiply(&xt, &x);
    let xtx_inv = inverse(&xtx);
    let xtx_inv_xt = matrix_multiply(&xtx_inv, &xt);
    let result = matrix_multiply(&xtx_inv_xt, &y);

    // Flatten and print
    let flat_result: Vec<f64> = result.into_iter().flatten().collect();
    let text: Vec<String> = flat_result.iter().map(|b| format!("{:.4}", b)).collect();
    println!("[{}]", text.join(" "));
}

fn transpose(matrix: &Vec<Vec<f64>>) -> Vec<Vec<f64>> {
    let rows = matrix.len();
    let cols = matrix[0].len();
    let mut result = vec![vec![0.0; rows]; cols];
    for i in 0..rows {
        for j in 0..cols {
            result[j][i] = matrix[i][j];
        }
    }
    result
}

fn matrix_multiply(a: &Vec<Vec<f64>>, b: &Vec<Vec<f64>>) -> Vec<Vec<f64>> {
    let a_rows = a.len();
    let a_cols = a[0].len();
    let b_cols = b[0].len();
    let mut result = vec![vec![0.0; b_cols]; a_rows];

    for i in 0..a_rows {
        for j in 0..b_cols {
            for k in 0..a_cols {
                result[i][j] += a[i][k] * b[k][j];
            }
        }
    }
    result
}

fn inverse(matrix: &Vec<Vec<f64>>) -> Vec<Vec<f64>> {
    let n = matrix.len();
    let mut augmented: Vec<Vec<f64>> = matrix
        .iter()
        .enumerate()
        .map(|(i, row)| {
            let mut new_row = row.clone();
            let mut identity = vec![0.0; n];
            identity[i] = 1.0;
            new_row.extend(identity);
            new_row
        })
        .collect();

    // Gaussian elimination
    for i in 0..n {
        let mut max_el = augmented[i][i].abs();
        let mut max_row = i;
        for k in (i + 1)..n {
            if augmented[k][i].abs() > max_el {
                max_el = augmented[k][i].abs();
                max_row = k;
            }
        }

        augmented.swap(i, max_row);

        for k in (i + 1)..n {
            let factor = augmented[k][i] / augmented[i][i];
            for j in i..(2 * n) {
                augmented[k][j] -= factor * augmented[i][j];
            }
        }
    }

    // Back substitution
    for i in (0..n).rev() {
        for j in (0..i).rev() {
            let factor = augmented[j][i] / augmented[i][i];
            for k in (i..(2 * n)).rev() {
                augmented[j][k] -= factor * augmented[i][k];
            }
        }
        let divisor = augmented[i][i];
        for j in (i..(2 * n)).rev() {
            augmented[i][j] /= divisor;
        }
    }

    augmented.into_iter().map(|row| row[n..].to_vec()).collect()
}
