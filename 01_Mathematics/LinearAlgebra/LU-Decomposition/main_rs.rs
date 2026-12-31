---
[dependencies]
---
// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Matrix = Vec<Vec<f64>>;

fn matrix_multiply(a: &Matrix, b: &Matrix) -> Matrix {
    let rows1 = a.len();
    let cols1 = a[0].len();
    let rows2 = b.len();
    let cols2 = b[0].len();

    if cols1 != rows2 {
        panic!("Matrix dimensions do not match for multiplication");
    }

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

fn pivotize(m: &Matrix) -> Matrix {
    let n = m.len();
    let mut im = vec![vec![0.0; n]; n];
    for i in 0..n {
        im[i][i] = 1.0;
    }

    for i in 0..n {
        let mut max = m[i][i];
        let mut row = i;
        for j in i..n {
            if m[j][i] > max {
                max = m[j][i];
                row = j;
            }
        }
        if i != row {
            im.swap(i, row);
        }
    }
    im
}

fn lu(a: &Matrix) -> (Matrix, Matrix, Matrix) {
    let n = a.len();
    let mut l = vec![vec![0.0; n]; n];
    let mut u = vec![vec![0.0; n]; n];
    let p = pivotize(a);
    let a2 = matrix_multiply(&p, a);

    for j in 0..n {
        l[j][j] = 1.0;
        for i in 0..j + 1 {
            let mut sum = 0.0;
            for k in 0..i {
                sum += u[k][j] * l[i][k];
            }
            u[i][j] = a2[i][j] - sum;
        }
        for i in j..n {
            let mut sum2 = 0.0;
            for k in 0..j {
                sum2 += u[k][j] * l[i][k];
            }
            l[i][j] = (a2[i][j] - sum2) / u[j][j];
        }
    }
    (l, u, p)
}

fn print_matrix(title: &str, m: &Matrix, precision: usize, width: usize) {
    println!("\n{}", title);
    for row in m {
        let row_content: Vec<String> = row
            .iter()
            .map(|&n| {
                format!(
                    "{:>width$.precision$}",
                    n,
                    width = width,
                    precision = precision
                )
            })
            .collect();
        println!("[ {} ]", row_content.join("  "));
    }
}

fn main() {
    // Example 1
    let a1: Matrix = vec![
        vec![1.0, 3.0, 5.0],
        vec![2.0, 4.0, 7.0],
        vec![1.0, 1.0, 0.0],
    ];
    let (l1, u1, p1) = lu(&a1);
    println!("EXAMPLE 1:-");
    print_matrix("A:", &a1, 0, 1);
    print_matrix("L:", &l1, 5, 7);
    print_matrix("U:", &u1, 5, 8);
    print_matrix("P:", &p1, 0, 1);

    // Example 2
    let a2: Matrix = vec![
        vec![11.0, 9.0, 24.0, 2.0],
        vec![1.0, 5.0, 2.0, 6.0],
        vec![3.0, 17.0, 18.0, 1.0],
        vec![2.0, 5.0, 7.0, 1.0],
    ];
    let (l2, u2, p2) = lu(&a2);
    println!("\nEXAMPLE 2:-");
    print_matrix("A:", &a2, 0, 2);
    print_matrix("L:", &l2, 5, 7);
    print_matrix("U:", &u2, 5, 8);
    print_matrix("P:", &p2, 0, 1);
}
