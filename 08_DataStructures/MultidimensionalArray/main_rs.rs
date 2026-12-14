---
[dependencies]
ndarray = "0.16.1"
---
// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use ndarray::{Array2, ShapeBuilder};

fn main() {
    // 1. Create a C-order (Row-major) array
    let a = Array2::from_shape_vec((2, 2), vec![1, 2, 3, 4]).unwrap();
    println!("a:");
    print_ndarray(&a);
    println!();

    // 2. Create an F-order (Column-major) array
    let b = Array2::from_shape_vec((2, 2).f(), vec![1, 3, 2, 4]).unwrap();
    println!("b:");
    print_ndarray(&b);
    println!();

    // 3. Reshape operations
    let reshaped_a = reshape(&a);
    println!("reshaped a:");
    println!("[{}]\n", format_vec(&reshaped_a));

    let reshaped_b = reshape(&b);
    println!("reshaped b:");
    println!("[{}]\n", format_vec(&reshaped_b));

    let reshaped_b_order_a = reshape_order_f(&b);
    println!("reshaped b order a:");
    println!("[{}]", format_vec(&reshaped_b_order_a));
}

/// Mimics NumPy's 2D array printing style: [[1 2]\n [3 4]]
fn print_ndarray(array: &Array2<i32>) {
    let rows: Vec<String> = array
        .rows()
        .into_iter()
        .map(|row| format!("[{}]", format_vec(&row.to_vec())))
        .collect();
    println!("[{}]", rows.join("\n "));
}

/// Mimics NumPy's 1D array printing style: 1 2 3 4
fn format_vec(v: &[i32]) -> String {
    v.iter()
        .map(|x| x.to_string())
        .collect::<Vec<_>>()
        .join(" ")
}

/// Standard flattening (follows logical layout)
fn reshape(array: &Array2<i32>) -> Vec<i32> {
    array.iter().cloned().collect()
}

/// Column-major flattening
fn reshape_order_f(array: &Array2<i32>) -> Vec<i32> {
    let mut result = Vec::with_capacity(array.len());
    for col in 0..array.ncols() {
        for row in 0..array.nrows() {
            result.push(array[[row, col]]);
        }
    }
    result
}