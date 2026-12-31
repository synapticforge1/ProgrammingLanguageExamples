---
[dependencies]
---
// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn matrix_multiply(a: &Vec<Vec<f64>>, b: &Vec<Vec<f64>>) -> Vec<Vec<f64>> {
    let rows1 = a.len();
    let cols1 = a[0].len();
    let rows2 = b.len();
    let cols2 = b[0].len();

    if cols1 != rows2 {
        panic!("Matrix dimensions do not match for multiplication");
    }

    // Initialize the result matrix with zeros
    let mut result = vec![vec![0.0; cols2]; rows1];

    for i in 0..rows1 {
        for j in 0..cols2 {
            for k in 0..rows2 {
                result[i][j] += a[i][k] * b[k][j];
            }
        }
    }

    result
}

fn print_matrix(m: &Vec<Vec<f64>>) {
    for row in m {
        let formatted_row: Vec<String> = row
            .iter()
            .map(|val| format!("{:>8.2}", val)) // 8 char width, 2 decimal places
            .collect();
        println!("[{}]", formatted_row.join(", "));
    }
}

fn main() {
    let m1 = vec![
        vec![-1.0, 1.0, 4.0],
        vec![6.0, -4.0, 2.0],
        vec![-3.0, 5.0, 0.0],
        vec![3.0, 7.0, -2.0],
    ];

    let m2 = vec![
        vec![-1.0, 1.0, 4.0, 8.0],
        vec![6.0, 9.0, 10.0, 2.0],
        vec![11.0, -4.0, 5.0, -3.0],
    ];

    let result = matrix_multiply(&m1, &m2);
    print_matrix(&result);
}
