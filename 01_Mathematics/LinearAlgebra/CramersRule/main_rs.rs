---
[dependencies]
---
// Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the results print with {:?} so a whole number shows as 2.0, as main_py.py prints it (the standard, D5).
fn range(n: usize) -> Vec<usize> {
    (0..n).collect()
}

struct PermResult {
    perms: Vec<Vec<usize>>,
    signs: Vec<i32>,
}

fn johnson_trotter(n: usize) -> PermResult {
    let mut p: Vec<usize> = range(n);
    let mut q: Vec<usize> = range(n);
    let mut d: Vec<i32> = vec![-1; n];
    let mut perms = Vec::new();
    let mut signs = Vec::new();
    let mut sign = 1;

    fn permute(k: usize, p: &mut Vec<usize>, q: &mut Vec<usize>, d: &mut Vec<i32>,
                perms: &mut Vec<Vec<usize>>, signs: &mut Vec<i32>, sign: &mut i32, n: usize) {
        if k >= n {
            perms.push(p.clone());
            signs.push(*sign);
            *sign *= -1;
            return;
        }
        permute(k + 1, p, q, d, perms, signs, sign, n);
        for _ in 0..k {
            let offset = (q[k] as isize + d[k] as isize) as usize;
            let z = p[offset];
            p[q[k]] = z;
            p[offset] = k;
            q[z] = q[k];
            q[k] = offset;
            permute(k + 1, p, q, d, perms, signs, sign, n);
        }
        d[k] *= -1;
    }

    permute(0, &mut p, &mut q, &mut d, &mut perms, &mut signs, &mut sign, n);
    PermResult { perms, signs }
}

fn determinant(m: &[Vec<f64>]) -> f64 {
    let n = m.len();
    let res = johnson_trotter(n);
    let mut sum = 0.0;
    for i in 0..res.perms.len() {
        let mut prod = 1.0;
        for j in 0..n {
            prod *= m[j][res.perms[i][j]];
        }
        sum += (res.signs[i] as f64) * prod;
    }
    sum
}

fn cramer(m: &[Vec<f64>], d: &[f64]) -> Vec<f64> {
    let divisor = determinant(m);
    if divisor.abs() < 1e-10 { panic!("Singular matrix"); }
    let n = m.len();
    let mut result = vec![0.0; n];

    for col in 0..n {
        let mut mi = m.to_vec();
        for row in 0..n {
            mi[row][col] = d[row];
        }
        result[col] = determinant(&mi) / divisor;
    }
    result
}

fn main() {
    let matrix = vec![
        vec![2.0, -1.0, 5.0, 1.0],
        vec![3.0, 2.0, 2.0, -6.0],
        vec![1.0, 3.0, 3.0, -1.0],
        vec![5.0, -2.0, -3.0, 3.0],
    ];
    let vector = vec![-3.0, -32.0, -47.0, 49.0];

    let sol = cramer(&matrix, &vector);
    println!("w = {:?}, x = {:?}, y = {:?}, z = {:?}", sol[0], sol[1], sol[2], sol[3]);
}