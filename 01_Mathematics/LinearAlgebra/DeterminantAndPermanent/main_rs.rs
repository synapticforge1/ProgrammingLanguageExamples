---
[dependencies]
---
// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): the matrices and sums are f64 (they were i64) and print with {:?}, so a whole number shows as 1.0 and -360.0.
fn johnson_trotter(n: usize) -> Vec<Vec<usize>> {
    let mut perms = Vec::new();
    let mut p: Vec<usize> = (0..n).collect();
    let mut q: Vec<usize> = (0..n).collect();
    let mut d: Vec<i32> = vec![-1; n];

    fn permute(k: usize, p: &mut Vec<usize>, q: &mut Vec<usize>, d: &mut Vec<i32>, perms: &mut Vec<Vec<usize>>, n: usize) {
        if k >= n {
            perms.push(p.clone());
            return;
        }
        permute(k + 1, p, q, d, perms, n);
        for _ in 0..k {
            let z = p[(q[k] as i32 + d[k]) as usize];
            p[q[k]] = z;
            p[(q[k] as i32 + d[k]) as usize] = k;
            q[z] = q[k];
            q[k] = (q[k] as i32 + d[k]) as usize;
            permute(k + 1, p, q, d, perms, n);
        }
        d[k] *= -1;
    }

    permute(0, &mut p, &mut q, &mut d, &mut perms, n);
    perms
}

fn determinant(m: &[Vec<f64>]) -> f64 {
    let n = m.len();
    let perms = johnson_trotter(n);
    let mut signs = Vec::new();
    let mut sign = 1.0;

    let mut pp: Vec<usize> = (0..n).collect();
    let mut qq: Vec<usize> = (0..n).collect();
    let mut dd: Vec<i32> = vec![-1; n];

    fn collect_signs(k: usize, pp: &mut Vec<usize>, qq: &mut Vec<usize>, dd: &mut Vec<i32>, signs: &mut Vec<f64>, sign: &mut f64, n: usize) {
        if k >= n {
            signs.push(*sign);
            *sign *= -1.0;
            return;
        }
        collect_signs(k + 1, pp, qq, dd, signs, sign, n);
        for _ in 0..k {
            let z = pp[(qq[k] as i32 + dd[k]) as usize];
            pp[qq[k]] = z;
            pp[(qq[k] as i32 + dd[k]) as usize] = k;
            qq[z] = qq[k];
            qq[k] = (qq[k] as i32 + dd[k]) as usize;
            collect_signs(k + 1, pp, qq, dd, signs, sign, n);
        }
        dd[k] *= -1;
    }
    collect_signs(0, &mut pp, &mut qq, &mut dd, &mut signs, &mut sign, n);

    let mut sum = 0.0;
    for i in 0..perms.len() {
        let mut prod = 1.0;
        for j in 0..n {
            prod *= m[j][perms[i][j]];
        }
        sum += signs[i] * prod;
    }
    sum
}

fn permanent(m: &[Vec<f64>]) -> f64 {
    let n = m.len();
    let perms = johnson_trotter(n);
    let mut sum = 0.0;
    for perm in perms {
        let mut prod = 1.0;
        for i in 0..n {
            prod *= m[i][perm[i]];
        }
        sum += prod;
    }
    sum
}

fn main() {
    let matrices = vec![
        vec![vec![1.0]],
        vec![vec![1.0,2.0], vec![3.0,4.0]],
        vec![vec![2.0,9.0,4.0], vec![7.0,5.0,3.0], vec![6.0,1.0,8.0]],
        vec![
            vec![1.0,2.0,3.0,4.0],
            vec![4.0,5.0,6.0,7.0],
            vec![7.0,8.0,9.0,10.0],
            vec![10.0,11.0,12.0,13.0],
        ],
    ];

    for m in matrices {
        println!("m{} ->", m.len());
        println!("  determinant = {:?}", determinant(&m));
        println!("  permanent   = {:?}\n", permanent(&m));
    }
}