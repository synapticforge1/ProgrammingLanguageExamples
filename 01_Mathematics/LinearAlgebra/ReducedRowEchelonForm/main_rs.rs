---
[dependencies]
---
// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: each number prints with {:?} (Rust Debug), which gives 1.0 and -0.0 like main_py.py; to_string() printed 1 and -0.
fn to_reduced_row_echelon_form(m: &mut Vec<Vec<f64>>) {
    if m.is_empty() {
        return;
    }

    let row_count = m.len();
    let column_count = m[0].len();
    let mut lead = 0;

    for r in 0..row_count {
        if lead >= column_count {
            return;
        }
        let mut i = r;
        while m[i][lead] == 0.0 {
            i += 1;
            if i == row_count {
                i = r;
                lead += 1;
                if column_count == lead {
                    return;
                }
            }
        }

        m.swap(i, r);

        let lv = m[r][lead];
        // Normalize the pivot row
        for j in 0..column_count {
            m[r][j] /= lv;
        }

        for i in 0..row_count {
            if i != r {
                let lv = m[i][lead];
                // Subtract pivot row from other rows
                for j in 0..column_count {
                    m[i][j] -= lv * m[r][j];
                }
            }
        }
        lead += 1;
    }
}

fn main() {
    let mut mtx = vec![
        vec![1.0, 2.0, -1.0, -4.0],
        vec![2.0, 3.0, -1.0, -11.0],
        vec![-2.0, 0.0, -3.0, 22.0],
    ];

    to_reduced_row_echelon_form(&mut mtx);

    for rw in mtx {
        // Formats numbers similar to Python's float string representation
        let formatted_row: Vec<String> = rw.iter().map(|&val| format!("{:?}", val)).collect();
        println!("[{}]", formatted_row.join(", "));
    }
}
