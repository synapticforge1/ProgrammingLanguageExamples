---
[dependencies]
---
// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    let dim = [4, 5];
    let mut array: Vec<Vec<i32>> = vec![vec![0; dim[1]]; dim[0]];

    for i in 0..dim[0] {
        for j in 0..dim[1] {
            array[i][j] = 1 + i as i32 + j as i32;
        }
    }

    for row in &array {
        // Format: [ 1, 2, 3, 4, 5 ]
        let formatted = row
            .iter()
            .map(|&n| n.to_string())
            .collect::<Vec<_>>()
            .join(", ");
        println!("[ {} ]", formatted);
    }
}
