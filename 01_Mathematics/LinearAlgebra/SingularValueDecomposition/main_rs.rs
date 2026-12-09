---
[dependencies]
nalgebra = "0.33"
---

use nalgebra::Matrix2;

fn main() {
    // 1. Create a 2x2 matrix
    // nalgebra is column-major by default, but Matrix2::new 
    // takes arguments in row-major order for readability.
    let m = Matrix2::new(
        3.0, 0.0, 
        4.0, 5.0
    );

    // 2. Perform SVD
    // We request both U and V matrices
    let svd = m.svd(true, true);

    // 3. Print U factor
    println!("U factor:");
    if let Some(u) = svd.u {
        for row in u.row_iter() {
            // Formatting to match your TS output style
            let row_vec: Vec<String> = row.iter().map(|val| val.to_string()).collect();
            println!("[{}]", row_vec.join(", "));
        }
    }

    // 4. Print Singular values
    println!("\nSingular values:");
    let s_formatted: Vec<String> = svd.singular_values
        .iter()
        .map(|val| format!("{:.10}", val))
        .collect();
    println!("[{}]", s_formatted.join(", "));

    // 5. Print VT factor
    // nalgebra provides V_t (V transposed) directly via v_t
    println!("\nVT factor:");
    if let Some(vt) = svd.v_t {
        for row in vt.row_iter() {
            let row_vec: Vec<String> = row.iter().map(|val| val.to_string()).collect();
            println!("[{}]", row_vec.join(", "));
        }
    }
}