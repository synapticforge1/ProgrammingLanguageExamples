---
[dependencies]
---
// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): ", " between values and points, and a whole number prints with ".0" (Debug format {:?}).
fn centroid(pts: &Vec<Vec<f64>>) {
    let n = pts.len();
    if n == 0 { return; }
    let d = pts[0].len();
    let mut ctr = vec![0.0; d];

    for j in 0..d {
        for i in 0..n {
            ctr[j] += pts[i][j];
        }
        ctr[j] /= n as f64;
    }

    let points_str: Vec<String> = pts.iter().map(|p| format!("{{{}}}", p.iter().map(|v| format!("{:?}", v)).collect::<Vec<_>>().join(", "))).collect();
    let ctr_str = ctr.iter().map(|v| format!("{:?}", v)).collect::<Vec<_>>().join(", ");

    println!("{{{}}} => Centroid: {{{}}}", points_str.join(", "), ctr_str);
}

fn main() {
    let pts1 = vec![vec![1.0], vec![2.0], vec![3.0]];
    let pts2 = vec![vec![8.0, 2.0], vec![0.0, 0.0]];
    let pts3 = vec![vec![5.0, 5.0, 0.0], vec![10.0, 10.0, 0.0]];
    let pts4 = vec![
        vec![1.0, 3.1, 6.5],
        vec![-2.0, -5.0, 3.4],
        vec![-7.0, -4.0, 9.0],
        vec![2.0, 0.0, 3.0]
    ];
    let pts5 = vec![
        vec![0.0, 0.0, 0.0, 0.0, 1.0],
        vec![0.0, 0.0, 0.0, 1.0, 0.0],
        vec![0.0, 0.0, 1.0, 0.0, 0.0],
        vec![0.0, 1.0, 0.0, 0.0, 0.0]
    ];

    centroid(&pts1);
    centroid(&pts2);
    centroid(&pts3);
    centroid(&pts4);
    centroid(&pts5);
}