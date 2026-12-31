---
[dependencies]
---
// Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: round() adds 0.0 so a rounded -0.0 prints as 0, like Python's integer round(); output now matches main_py.py.
use std::fmt;

#[derive(Debug, Clone, PartialEq)]
struct Matrix {
    data: Vec<Vec<f64>>,
    rows: usize,
    cols: usize,
}

impl Matrix {
    fn new(data: Vec<Vec<f64>>) -> Self {
        let rows = data.len();
        let cols = if rows > 0 { data[0].len() } else { 0 };
        Matrix { data, rows, cols }
    }

    fn block(blocks: Vec<Vec<Matrix>>) -> Self {
        let mut data = Vec::new();
        for row_blocks in blocks {
            let inner_rows = row_blocks[0].rows;
            for i in 0..inner_rows {
                let mut new_row = Vec::new();
                for block in &row_blocks {
                    new_row.extend(block.data[i].clone());
                }
                data.push(new_row);
            }
        }
        Matrix::new(data)
    }

    fn dot(&self, other: &Matrix) -> Matrix {
        assert_eq!(self.cols, other.rows);
        let mut result = vec![vec![0.0; other.cols]; self.rows];
        for i in 0..self.rows {
            for j in 0..other.cols {
                for k in 0..self.cols {
                    result[i][j] += self.data[i][k] * other.data[k][j];
                }
            }
        }
        Matrix::new(result)
    }

    fn add(&self, other: &Matrix) -> Matrix {
        let data = self
            .data
            .iter()
            .zip(&other.data)
            .map(|(r1, r2)| r1.iter().zip(r2).map(|(a, b)| a + b).collect())
            .collect();
        Matrix::new(data)
    }

    fn sub(&self, other: &Matrix) -> Matrix {
        let data = self
            .data
            .iter()
            .zip(&other.data)
            .map(|(r1, r2)| r1.iter().zip(r2).map(|(a, b)| a - b).collect())
            .collect();
        Matrix::new(data)
    }

    fn strassen(&self, b: &Matrix) -> Matrix {
        let n = self.rows;
        assert_eq!(self.rows, self.cols, "Must be square");
        assert_eq!(self.rows, b.rows, "Shapes must match");
        assert!(n > 0 && (n & (n - 1)) == 0, "Size must be power of 2");

        if n == 1 {
            return self.dot(b);
        }

        let p = n / 2;

        let a11 = Matrix::new(self.data[..p].iter().map(|r| r[..p].to_vec()).collect());
        let a12 = Matrix::new(self.data[..p].iter().map(|r| r[p..].to_vec()).collect());
        let a21 = Matrix::new(self.data[p..].iter().map(|r| r[..p].to_vec()).collect());
        let a22 = Matrix::new(self.data[p..].iter().map(|r| r[p..].to_vec()).collect());

        let b11 = Matrix::new(b.data[..p].iter().map(|r| r[..p].to_vec()).collect());
        let b12 = Matrix::new(b.data[..p].iter().map(|r| r[p..].to_vec()).collect());
        let b21 = Matrix::new(b.data[p..].iter().map(|r| r[..p].to_vec()).collect());
        let b22 = Matrix::new(b.data[p..].iter().map(|r| r[p..].to_vec()).collect());

        let m1 = (a11.add(&a22)).strassen(&(b11.add(&b22)));
        let m2 = (a21.add(&a22)).strassen(&b11);
        let m3 = a11.strassen(&(b12.sub(&b22)));
        let m4 = a22.strassen(&(b21.sub(&b11)));
        let m5 = (a11.add(&a12)).strassen(&b22);
        let m6 = (a21.sub(&a11)).strassen(&(b11.add(&b12)));
        let m7 = (a12.sub(&a22)).strassen(&(b21.add(&b22)));

        let c11 = m1.add(&m4).sub(&m5).add(&m7);
        let c12 = m3.add(&m5);
        let c21 = m2.add(&m4);
        let c22 = m1.sub(&m2).add(&m3).add(&m6);

        Matrix::block(vec![vec![c11, c12], vec![c21, c22]])
    }

    fn round(&self, ndigits: i32) -> Matrix {
        let factor = 10.0_f64.powi(ndigits);
        let data = self
            .data
            .iter()
            .map(|r| r.iter().map(|v| (v * factor).round() / factor + 0.0).collect())
            .collect();
        Matrix::new(data)
    }
}

// Custom formatting to match Python's [[1, 2], [3, 4]]
impl fmt::Display for Matrix {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "[")?;
        for (i, row) in self.data.iter().enumerate() {
            write!(f, "[")?;
            for (j, val) in row.iter().enumerate() {
                write!(f, "{}", val)?;
                if j < row.len() - 1 {
                    write!(f, ", ")?;
                }
            }
            write!(f, "]")?;
            if i < self.data.len() - 1 {
                write!(f, ", ")?;
            }
        }
        write!(f, "]")
    }
}

fn main() {
    let a = Matrix::new(vec![vec![1.0, 2.0], vec![3.0, 4.0]]);
    let b = Matrix::new(vec![vec![5.0, 6.0], vec![7.0, 8.0]]);
    let c = Matrix::new(vec![
        vec![1.0, 1.0, 1.0, 1.0],
        vec![2.0, 4.0, 8.0, 16.0],
        vec![3.0, 9.0, 27.0, 81.0],
        vec![4.0, 16.0, 64.0, 256.0],
    ]);
    let d = Matrix::new(vec![
        vec![4.0, -3.0, 4.0 / 3.0, -1.0 / 4.0],
        vec![-13.0 / 3.0, 19.0 / 4.0, -7.0 / 3.0, 11.0 / 24.0],
        vec![3.0 / 2.0, -2.0, 7.0 / 6.0, -1.0 / 4.0],
        vec![-1.0 / 6.0, 1.0 / 4.0, -1.0 / 6.0, 1.0 / 24.0],
    ]);
    let e = Matrix::new(vec![
        vec![1.0, 2.0, 3.0, 4.0],
        vec![5.0, 6.0, 7.0, 8.0],
        vec![9.0, 10.0, 11.0, 12.0],
        vec![13.0, 14.0, 15.0, 16.0],
    ]);
    let f = Matrix::new(vec![
        vec![1.0, 0.0, 0.0, 0.0],
        vec![0.0, 1.0, 0.0, 0.0],
        vec![0.0, 0.0, 1.0, 0.0],
        vec![0.0, 0.0, 0.0, 1.0],
    ]);

    println!("Naive matrix multiplication:");
    println!("  a * b = {}", a.dot(&b));
    println!("  c * d = {}", c.dot(&d).round(0));
    println!("  e * f = {}", e.dot(&f));

    println!("Strassen's matrix multiplication:");
    println!("  a * b = {}", a.strassen(&b));
    println!("  c * d = {}", c.strassen(&d).round(0));
    println!("  e * f = {}", e.strassen(&f));
}
