---
[dependencies]
---
// Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): each line is the result then the expected result, written True or False (show) instead of true or false.
fn show(b: bool) -> &'static str {
    if b { "True" } else { "False" }
}

fn det(m: &[[f64; 3]; 3]) -> f64 {
    m[0][0] * (m[1][1] * m[2][2] - m[2][1] * m[1][2]) -
    m[0][1] * (m[1][0] * m[2][2] - m[2][0] * m[1][2]) +
    m[0][2] * (m[1][0] * m[2][1] - m[2][0] * m[1][1])
}

fn check_tri_winding(tri: &[[f64; 2]; 3], allow_reversed: bool) -> [[f64; 3]; 3] {
    let mut trisq = [
        [tri[0][0], tri[0][1], 1.0],
        [tri[1][0], tri[1][1], 1.0],  // Fixed: tri[1][1]
        [tri[2][0], tri[2][1], 1.0],
    ];

    if det(&trisq) < 0.0 {
        if allow_reversed {
            trisq.swap(1, 2);
        } else {
            panic!("triangle has wrong winding direction");
        }
    }
    trisq
}

fn tri_tri_2d(
    t1: &[[f64; 2]; 3],
    t2: &[[f64; 2]; 3],
    eps: f64,
    allow_reversed: bool,
    on_boundary: bool,
) -> bool {
    let t1s = check_tri_winding(t1, allow_reversed);
    let t2s = check_tri_winding(t2, allow_reversed);

    let chk_edge = |x: &[[f64; 3]; 3]| -> bool {
        let d = det(x);
        if on_boundary { d < eps } else { d <= eps }
    };

    for i in 0..3 {
        let edge = [t1s[i], t1s[(i + 1) % 3]];
        let m0 = [edge[0], edge[1], t2s[0]];
        let m1 = [edge[0], edge[1], t2s[1]];
        let m2 = [edge[0], edge[1], t2s[2]];
        if chk_edge(&m0) && chk_edge(&m1) && chk_edge(&m2) {
            return false;
        }
    }

    for i in 0..3 {
        let edge = [t2s[i], t2s[(i + 1) % 3]];
        let m0 = [edge[0], edge[1], t1s[0]];
        let m1 = [edge[0], edge[1], t1s[1]];
        let m2 = [edge[0], edge[1], t1s[2]];
        if chk_edge(&m0) && chk_edge(&m1) && chk_edge(&m2) {
            return false;
        }
    }

    true
}

fn main() {
    let t1 = [[0.0, 0.0], [5.0, 0.0], [0.0, 5.0]];
    let t2 = [[0.0, 0.0], [5.0, 0.0], [0.0, 6.0]];
    println!("{} True", show(tri_tri_2d(&t1, &t2, 0.0, false, true)));

    let t1 = [[0.0, 0.0], [0.0, 5.0], [5.0, 0.0]];
    let t2 = [[0.0, 0.0], [0.0, 6.0], [5.0, 0.0]];
    println!("{} True", show(tri_tri_2d(&t1, &t2, 0.0, true, true)));

    let t1 = [[0.0, 0.0], [5.0, 0.0], [0.0, 5.0]];
    let t2 = [[-10.0, 0.0], [-5.0, 0.0], [-1.0, 6.0]];
    println!("{} False", show(tri_tri_2d(&t1, &t2, 0.0, false, true)));

    let t1 = [[0.0, 0.0], [5.0, 0.0], [2.5, 5.0]];
    let t2 = [[0.0, 4.0], [2.5, -1.0], [5.0, 4.0]];
    println!("{} True", show(tri_tri_2d(&t1, &t2, 0.0, false, true)));

    let t1 = [[0.0, 0.0], [1.0, 1.0], [0.0, 2.0]];
    let t2 = [[2.0, 1.0], [3.0, 0.0], [3.0, 2.0]];
    println!("{} False", show(tri_tri_2d(&t1, &t2, 0.0, false, true)));

    let t1 = [[0.0, 0.0], [1.0, 1.0], [0.0, 2.0]];
    let t2 = [[2.0, 1.0], [3.0, -2.0], [3.0, 4.0]];
    println!("{} False", show(tri_tri_2d(&t1, &t2, 0.0, false, true)));

    let t1 = [[0.0, 0.0], [1.0, 0.0], [0.0, 1.0]];
    let t2 = [[1.0, 0.0], [2.0, 0.0], [1.0, 1.0]];
    println!("{} True", show(tri_tri_2d(&t1, &t2, 0.0, false, true)));
    println!("{} False", show(tri_tri_2d(&t1, &t2, 0.0, false, false)));
}