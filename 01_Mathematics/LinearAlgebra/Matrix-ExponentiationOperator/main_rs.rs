---
[dependencies]
---
// Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn matrix_mul(m1: &Vec<Vec<i32>>, m2: &Vec<Vec<i32>>) -> Vec<Vec<i32>> {
    let rows = m1.len();
    let cols = m2[0].len();
    let inner = m2.len();

    let mut result = vec![vec![0; cols]; rows];

    for i in 0..rows {
        for j in 0..cols {
            for k in 0..inner {
                result[i][j] += m1[i][k] * m2[k][j];
            }
        }
    }
    result
}

fn identity(size: usize) -> Vec<Vec<i32>> {
    (0..size)
        .map(|i| (0..size).map(|j| if i == j { 1 } else { 0 }).collect())
        .collect()
}

fn matrix_exp(m: &Vec<Vec<i32>>, pow: u32) -> Vec<Vec<i32>> {
    let mut accumulator = identity(m.len());
    for _ in 0..pow {
        accumulator = matrix_mul(&accumulator, m);
    }
    accumulator
}

fn print_table(data: &Vec<Vec<i32>>) {
    for row in data {
        let formatted_row: String = row
            .iter()
            .map(|cell| format!("{:>5}", cell))
            .collect::<Vec<String>>()
            .join(" ");
        println!("{}", formatted_row);
    }
}

fn main() {
    let m = vec![vec![3, 2], vec![2, 1]];

    for i in 0..11 {
        println!("\n{}:", i);
        let result = matrix_exp(&m, i as u32);
        print_table(&result);
    }
}
