---
[dependencies]
---
// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::fmt;

struct Matrix(Vec<Vec<f64>>);

impl fmt::Display for Matrix {
    fn fmt(&self, f: &mut fmt::Formatter) -> fmt::Result {
        for row in &self.0 {
            for (i, val) in row.iter().enumerate() {
                if i > 0 { write!(f, ", ")?; }
                write!(f, "{:9.5}", val)?;
            }
            writeln!(f)?;
        }
        Ok(())
    }
}

fn cholesky(a: &Vec<Vec<f64>>) -> Vec<Vec<f64>> {
    let n = a.len();
    let mut ret = vec![vec![0.0; n]; n];

    for r in 0..n {
        for c in 0..=r {
            if c == r {
                let mut sum = 0.0;
                for k in 0..c {
                    sum += ret[c][k] * ret[c][k];
                }
                ret[c][c] = (a[c][c] - sum).sqrt();
            } else {
                let mut sum = 0.0;
                for k in 0..c {
                    sum += ret[r][k] * ret[c][k];
                }
                ret[r][c] = (a[r][c] - sum) / ret[c][c];
            }
        }
    }
    ret
}

fn main() {
    let test1 = vec![
        vec![25.0, 15.0, -5.0],
        vec![15.0, 18.0, 0.0],
        vec![-5.0, 0.0, 11.0]
    ];

    let test2 = vec![
        vec![18.0, 22.0, 54.0, 42.0],
        vec![22.0, 70.0, 86.0, 62.0],
        vec![54.0, 86.0, 174.0, 134.0],
        vec![42.0, 62.0, 134.0, 106.0]
    ];

    let chol1 = cholesky(&test1);
    let chol2 = cholesky(&test2);

    println!("Test 1:\n{}", Matrix(test1));
    println!("Lower Cholesky 1:\n{}", Matrix(chol1));

    println!("Test 2:\n{}", Matrix(test2));
    println!("Lower Cholesky 2:\n{}", Matrix(chol2));
}