---
[dependencies]
---
// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn transpose<T>(m: Vec<Vec<T>>) -> Vec<Vec<T>>
where
    T: Clone,
{
    if m.is_empty() || m[0].is_empty() {
        return m;
    }
    let col_count = m[0].len();
    (0..col_count)
        .map(|col_idx| m.iter().map(|row| row[col_idx].clone()).collect())
        .collect()
}

fn print_matrix<T: std::fmt::Debug>(label: &str, matrix: &[Vec<T>]) {
    println!("{}:", label);
    if matrix.is_empty() {
        println!("  []");
        return;
    }
    for row in matrix {
        println!("  {:?}", row);
    }
    println!();
}

fn main() {
    let lls = vec![vec![1, 2, 3], vec![4, 5, 6], vec![7, 8, 9]];

    print_matrix("Original", &lls);
    let result = transpose(lls);
    print_matrix("Transposed", &result);
}
