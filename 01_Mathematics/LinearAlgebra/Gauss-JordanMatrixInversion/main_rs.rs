---
[dependencies]
---
type Matrix = Vec<Vec<f64>>;

fn to_reduced_row_echelon_form(matrix: &Matrix) -> Matrix {
    let mut result = matrix.clone();
    let row_count = result.len();
    let col_count = result[0].len();
    let mut lead = 0;

    for r in 0..row_count {
        if col_count <= lead {
            return result;
        }
        let mut i = r;
        while result[i][lead] == 0.0 {
            i += 1;
            if row_count == i {
                i = r;
                lead += 1;
                if col_count == lead {
                    return result;
                }
            }
        }

        // Swap rows
        result.swap(i, r);

        let div = result[r][lead];
        if div != 0.0 {
            for j in 0..col_count {
                result[r][j] /= div;
            }
        }

        for k in 0..row_count {
            if k != r {
                let mult = result[k][lead];
                for j in 0..col_count {
                    result[k][j] -= result[r][j] * mult;
                }
            }
        }
        lead += 1;
    }
    result
}

fn inverse(matrix: &Matrix) -> Matrix {
    let n = matrix.len();
    // Create augmented matrix [A | I]
    let mut aug: Matrix = Vec::with_capacity(n);
    for i in 0..n {
        let mut row = matrix[i].clone();
        let mut identity_part = vec![0.0; n];
        identity_part[i] = 1.0;
        row.extend(identity_part);
        aug.push(row);
    }

    let rref = to_reduced_row_echelon_form(&aug);

    // Extract the right half [I | A^-1]
    rref.into_iter()
        .map(|row| row[n..].to_vec())
        .collect()
}

fn printf(matrix: &Matrix, title: &str) {
    println!("{}", title);
    println!("[");
    for row in matrix {
        print!("  [");
        for (i, &val) in row.iter().enumerate() {
            print!("{:>10.6}", val);
            if i < row.len() - 1 {
                print!(" ");
            }
        }
        println!(" ]");
    }
    println!("]\n");
}

fn main() {
    let a = vec![
        vec![1.0, 2.0, 3.0],
        vec![4.0, 1.0, 6.0],
        vec![7.0, 8.0, 9.0],
    ];
    printf(&inverse(&a), "Inverse of A is :");

    let b = vec![
        vec![2.0, -1.0, 0.0],
        vec![-1.0, 2.0, -1.0],
        vec![0.0, -1.0, 2.0],
    ];
    printf(&inverse(&b), "Inverse of B is :");
}