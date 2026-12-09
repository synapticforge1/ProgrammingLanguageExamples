use num-complex::Complex;

fn conjugate_transpose(m: &[Vec<Complex<f64>>]) -> Vec<Vec<Complex<f64>>> {
    let mut transposed = vec![vec![Complex::new(0.0, 0.0); m.len()]; m[0].len()];
    for (i, row) in m.iter().enumerate() {
        for (j, &val) in row.iter().enumerate() {
            transposed[j][i] = val.conj();
        }
    }
    transposed
}

fn mmul(ma: &[Vec<Complex<f64>>], mb: &[Vec<Complex<f64>>]) -> Vec<Vec<Complex<f64>>> {
    let mut result = vec![vec![Complex::new(0.0, 0.0); mb[0].len()]; ma.len()];
    for (i, row) in ma.iter().enumerate() {
        for j in 0..mb[0].len() {
            for (k, &val) in row.iter().enumerate() {
                result[i][j] += val * mb[k][j];
            }
        }
    }
    result
}

fn mi(size: usize) -> Vec<Vec<Complex<f64>>> {
    let mut m = vec![vec![Complex::new(0.0, 0.0); size]; size];
    for i in 0..size {
        m[i][i] = Complex::new(1.0, 0.0);
    }
    m
}

fn all_same(vector: &[Complex<f64>]) -> bool {
    vector.iter().all(|&item| item == vector[0])
}

fn all_near_same(vector: &[Complex<f64>], eps: f64) -> bool {
    vector.iter().all(|&item| {
        (item.re - vector[0].re).abs() < eps && (item.im - vector[0].im).abs() < eps
    })
}

fn is_equal(matrices: &[Vec<Vec<Complex<f64>>>], eps: f64) -> bool {
    let x = matrices.iter().map(|m| m.len()).collect::<Vec<_>>();
    if !all_same(&x) {
        return false;
    }
    let y = matrices.iter().map(|m| m[0].len()).collect::<Vec<_>>();
    if !all_same(&y) {
        return false;
    }
    for s in 0..x[0] {
        for t in 0..y[0] {
            let values = matrices.iter().map(|m| m[s][t]).collect::<Vec<_>>();
            if !all_near_same(&values, eps) {
                return false;
            }
        }
    }
    true
}

fn is_hermitian(m: &[Vec<Complex<f64>>], ct: &[Vec<Complex<f64>>]) -> bool {
    is_equal(&[m.to_vec(), ct.to_vec()], 1e-14)
}

fn is_normal(m: &[Vec<Complex<f64>>], ct: &[Vec<Complex<f64>>]) -> bool {
    is_equal(&[mmul(m, ct), mmul(ct, m)], 1e-14)
}

fn is_unitary(m: &[Vec<Complex<f64>>], ct: &[Vec<Complex<f64>>]) -> bool {
    let mct = mmul(m, ct);
    let ctm = mmul(ct, m);
    let ident = mi(mct.len());
    is_equal(&[mct, ctm, ident], 1e-14)
}

fn printm(comment: &str, m: &[Vec<Complex<f64>>]) {
    println!("{}", comment);
    for row in m {
        for val in row {
            print!("{:5.2} ", val);
        }
        println!();
    }
}

fn main() {
    let matrices = vec![
        vec![
            vec![Complex::new(3.0, 0.0), Complex::new(2.0, 1.0)],
            vec![Complex::new(2.0, -1.0), Complex::new(1.0, 0.0)],
        ],
        vec![
            vec![Complex::new(1.0, 0.0), Complex::new(1.0, 0.0), Complex::new(0.0, 0.0)],
            vec![Complex::new(0.0, 0.0), Complex::new(1.0, 0.0), Complex::new(1.0, 0.0)],
            vec![Complex::new(1.0, 0.0), Complex::new(0.0, 0.0), Complex::new(1.0, 0.0)],
        ],
        vec![
            vec![Complex::new(2f64.sqrt() / 2.0, 0.0), Complex::new(2f64.sqrt() / 2.0, 0.0), Complex::new(0.0, 0.0)],
            vec![Complex::new(0.0, 2f64.sqrt() / 2.0), Complex::new(0.0, -2f64.sqrt() / 2.0), Complex::new(0.0, 0.0)],
            vec![Complex::new(0.0, 0.0), Complex::new(0.0, 0.0), Complex::new(0.0, 1.0)],
        ],
    ];

    for matrix in matrices {
        printm("\nMatrix:", &matrix);
        let ct = conjugate_transpose(&matrix);
        printm("Its conjugate transpose:", &ct);
        println!("Hermitian? {}.", is_hermitian(&matrix, &ct));
        println!("Normal?    {}.", is_normal(&matrix, &ct));
        println!("Unitary?   {}.", is_unitary(&matrix, &ct));
    }
}