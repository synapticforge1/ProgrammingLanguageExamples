---
[dependencies]
---
// Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the first printed line is now "Identity_Matrix_n5:" (as main_py.py prints it) instead of "identity_matrix: n5".
fn identity_matrix(n: usize) -> Vec<Vec<i32>> {
    let eq = |x: usize, y: usize| if x == y { 1 } else { 0 };

    // Equivalent to Array.from({ length: n }, (_, i) => i)
    let xs: Vec<usize> = (0..n).collect();

    // Map rows and columns
    xs.iter()
        .map(|&x| xs.iter().map(|&y| eq(x, y)).collect())
        .collect()
}

fn main() {
    let n = 5;
    let matrix = identity_matrix(n);

    println!("\nIdentity_Matrix_n{}: ", n);

    // Formatting the output to match your TypeScript log
    let formatted_rows: Vec<String> = matrix
        .iter()
        .map(|row| {
            let row_str = row
                .iter()
                .map(|val| val.to_string())
                .collect::<Vec<String>>()
                .join(", ");
            format!("[{}]", row_str)
        })
        .collect();

    println!("\n{}", formatted_rows.join("\n"));
}
