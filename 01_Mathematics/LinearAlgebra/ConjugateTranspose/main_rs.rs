---
[dependencies]
---
// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): numbers print as "%g%+gj" (6 significant digits, "-0" for a negative zero), booleans print as True and False, the fields of a matrix are right-aligned to one width, and the second row of the third matrix is (0-0.707107j, 0+0.707107j) as in main_py.py.
use std::fmt;

#[derive(Clone, Copy)]
struct Complex {
    re: f64,
    im: f64,
}

impl Complex {
    fn conjugate(self) -> Self { Complex { re: self.re, im: -self.im } }
    fn plus(self, b: Self) -> Self { Complex { re: self.re + b.re, im: self.im + b.im } }
    fn times(self, b: Self) -> Self {
        Complex {
            re: self.re * b.re - self.im * b.im,
            im: self.re * b.im + self.im * b.re,
        }
    }
}

// C printf "%g" with 6 significant digits (the values here are never exact ties); plus = always show a sign ("%+g")
fn fmt_g(x: f64, plus: bool) -> String {
    let sign = if x.is_sign_negative() { "-" } else if plus { "+" } else { "" };
    let a = x.abs();
    if a == 0.0 { return format!("{}0", sign); }
    let sci = format!("{:.5e}", a);
    let exp: i32 = sci.split('e').nth(1).unwrap().parse().unwrap();
    let mut body = format!("{:.*}", (5 - exp).max(0) as usize, a);
    if body.contains('.') { body = body.trim_end_matches('0').trim_end_matches('.').to_string(); }
    format!("{}{}", sign, body)
}

impl fmt::Display for Complex {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        write!(f, "{}{}j", fmt_g(self.re, false), fmt_g(self.im, true))
    }
}

type Matrix = Vec<Vec<Complex>>;

fn conjugate_transpose(m: &Matrix) -> Matrix {
    let rows = m.len();
    let cols = m[0].len();
    (0..cols).map(|j| {
        (0..rows).map(|i| m[i][j].conjugate()).collect()
    }).collect()
}

fn mmul(a: &Matrix, b: &Matrix) -> Matrix {
    let ra = a.len();
    let ca = a[0].len();
    let cb = b[0].len();
    (0..ra).map(|i| {
        (0..cb).map(|j| {
            let mut sum = Complex { re: 0.0, im: 0.0 };
            for k in 0..ca {
                sum = sum.plus(a[i][k].times(b[k][j]));
            }
            sum
        }).collect()
    }).collect()
}

fn identity(n: usize) -> Matrix {
    (0..n).map(|i| {
        (0..n).map(|j| if i == j { Complex { re: 1.0, im: 0.0 } } else { Complex { re: 0.0, im: 0.0 } }).collect()
    }).collect()
}

fn all_near_same(vec: &[Complex], eps: f64) -> bool {
    if vec.is_empty() { return true; }
    let first = vec[0];
    vec.iter().all(|c| (first.re - c.re).abs() < eps && (first.im - c.im).abs() < eps)
}

fn matrices_equal(mats: &[Matrix], eps: f64) -> bool {
    let rows = mats[0].len();
    let cols = mats[0][0].len();
    for i in 0..rows {
        for j in 0..cols {
            let vals: Vec<Complex> = mats.iter().map(|m| m[i][j]).collect();
            if !all_near_same(&vals, eps) { return false; }
        }
    }
    true
}

fn is_hermitian(m: &Matrix, ct: &Matrix) -> bool { matrices_equal(&[m.clone(), ct.clone()], 1e-14) }
fn is_normal(m: &Matrix, ct: &Matrix) -> bool { matrices_equal(&[mmul(m, ct), mmul(ct, m)], 1e-14) }
fn is_unitary(m: &Matrix, ct: &Matrix) -> bool {
    let mct = mmul(m, ct);
    let ctm = mmul(ct, m);
    let id = identity(m.len());
    matrices_equal(&[mct, ctm, id], 1e-14)
}

fn print_matrix(comment: &str, m: &Matrix) {
    println!("{}", comment);
    let fields: Vec<Vec<String>> = m.iter().map(|row| row.iter().map(|c| c.to_string()).collect()).collect();
    let width = fields.iter().flatten().map(|f| f.len()).max().unwrap();
    for row in &fields {
        let s: Vec<String> = row.iter().map(|f| format!("{:>w$}", f, w = width)).collect();
        println!("{}", s.join(", "));
    }
}

fn py_bool(b: bool) -> &'static str { if b { "True" } else { "False" } }

fn main() {
    let matrices: Vec<Matrix> = vec![
        vec![
            vec![Complex { re: 3.0, im: 0.0 }, Complex { re: 2.0, im: 1.0 }],
            vec![Complex { re: 2.0, im: -1.0 }, Complex { re: 1.0, im: 0.0 }]
        ],
        vec![
            vec![Complex { re: 1.0, im: 0.0 }, Complex { re: 1.0, im: 0.0 }, Complex { re: 0.0, im: 0.0 }],
            vec![Complex { re: 0.0, im: 0.0 }, Complex { re: 1.0, im: 0.0 }, Complex { re: 1.0, im: 0.0 }],
            vec![Complex { re: 1.0, im: 0.0 }, Complex { re: 0.0, im: 0.0 }, Complex { re: 1.0, im: 0.0 }]
        ],
        vec![
            vec![Complex { re: 2f64.sqrt()/2.0, im: 0.0 }, Complex { re: 2f64.sqrt()/2.0, im: 0.0 }, Complex { re: 0.0, im: 0.0 }],
            vec![Complex { re: 0.0, im: -2f64.sqrt()/2.0 }, Complex { re: 0.0, im: 2f64.sqrt()/2.0 }, Complex { re: 0.0, im: 0.0 }],
            vec![Complex { re: 0.0, im: 0.0 }, Complex { re: 0.0, im: 0.0 }, Complex { re: 0.0, im: 1.0 }]
        ]
    ];

    for matrix in matrices {
        println!();
        print_matrix("Matrix:", &matrix);
        let ct = conjugate_transpose(&matrix);
        print_matrix("Its conjugate transpose:", &ct);
        println!("Hermitian? {}.", py_bool(is_hermitian(&matrix, &ct)));
        println!("Normal?    {}.", py_bool(is_normal(&matrix, &ct)));
        println!("Unitary?   {}.", py_bool(is_unitary(&matrix, &ct)));
    }
}