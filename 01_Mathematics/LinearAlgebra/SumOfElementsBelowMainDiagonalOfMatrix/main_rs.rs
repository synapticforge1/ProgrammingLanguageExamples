---
[dependencies]
---
// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn sum_of_elements_below_main_diagonal(matrix: &[&[i32]]) -> i32 {
    let mut sum = 0;

    // We start from row 1 because row 0 has no elements below the main diagonal
    for row in 1..matrix.len() {
        for col in 0..row {
            sum += matrix[row][col];
        }
    }

    sum
}

fn main() {
    let matrix: &[&[i32]] = &[
        &[1, 3, 7, 8, 10],
        &[2, 4, 16, 14, 4],
        &[3, 1, 9, 18, 11],
        &[12, 14, 17, 18, 20],
        &[7, 1, 3, 9, 5],
    ];

    let result = sum_of_elements_below_main_diagonal(matrix);
    println!("{}", result);
}
