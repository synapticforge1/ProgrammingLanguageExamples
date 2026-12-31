---
[dependencies]
---
// Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5, D74): labels and number format follow main_py.py: q:, r:, polyfit:, and each value rounded to 6 decimals in Python repr form (-0.0 as 0.0).

fn fmt(x: f64) -> String {
    let mut s = format!("{:.6}", x);
    while s.ends_with('0') && !s.ends_with(".0") {
        s.pop();
    }
    if s == "-0.0" {
        s = "0.0".to_string();
    }
    s
}

struct Matrix {
    rows: usize,
    cols: usize,
    data: Vec<Vec<f64>>,
}

impl Matrix {
    fn new(data: Vec<Vec<f64>>) -> Self {
        let rows = data.len();
        let cols = if rows > 0 { data[0].len() } else { 0 };
        Matrix { rows, cols, data }
    }

    fn eye(n: usize) -> Self {
        let mut data = vec![vec![0.0; n]; n];
        for i in 0..n {
            data[i][i] = 1.0;
        }
        Matrix::new(data)
    }

    fn multiply(&self, b: &Matrix) -> Matrix {
        let mut result_data = vec![vec![0.0; b.cols]; self.rows];
        for i in 0..self.rows {
            for j in 0..b.cols {
                for k in 0..self.cols {
                    result_data[i][j] += self.data[i][k] * b.data[k][j];
                }
            }
        }
        Matrix::new(result_data)
    }

    fn transpose(&self) -> Matrix {
        let mut result_data = vec![vec![0.0; self.rows]; self.cols];
        for i in 0..self.rows {
            for j in 0..self.cols {
                result_data[j][i] = self.data[i][j];
            }
        }
        Matrix::new(result_data)
    }

    fn subtract(&mut self, b: &Matrix) {
        for i in 0..self.rows {
            for j in 0..self.cols {
                self.data[i][j] -= b.data[i][j];
            }
        }
    }

    fn scalar_multiply(&mut self, scalar: f64) {
        for i in 0..self.rows {
            for j in 0..self.cols {
                self.data[i][j] *= scalar;
            }
        }
    }

    fn get_sub_matrix(
        &self,
        start_row: usize,
        end_row: usize,
        start_col: usize,
        end_col: usize,
    ) -> Matrix {
        let mut sub_data = vec![vec![0.0; end_col - start_col + 1]; end_row - start_row + 1];
        for i in start_row..=end_row {
            for j in start_col..=end_col {
                sub_data[i - start_row][j - start_col] = self.data[i][j];
            }
        }
        Matrix::new(sub_data)
    }

    fn set_sub_matrix(&mut self, start_row: usize, start_col: usize, sub_matrix: &Matrix) {
        for i in 0..sub_matrix.rows {
            for j in 0..sub_matrix.cols {
                self.data[start_row + i][start_col + j] = sub_matrix.data[i][j];
            }
        }
    }

    fn norm(&self) -> f64 {
        let mut sum = 0.0;
        for i in 0..self.rows {
            for j in 0..self.cols {
                sum += self.data[i][j] * self.data[i][j];
            }
        }
        sum.sqrt()
    }

    fn print(&self) {
        for row in &self.data {
            let formatted_row: Vec<String> = row
                .iter()
                .map(|val| fmt(*val))
                .collect();
            println!("[{}]", formatted_row.join(" "));
        }
    }
}

struct QRResult {
    q: Matrix,
    r: Matrix,
}

struct QRDecomposition;

impl QRDecomposition {
    fn qr(&self, a: &Matrix) -> QRResult {
        let m = a.rows;
        let n = a.cols;
        let mut q = Matrix::eye(m);
        let mut temp_a = Matrix::new(a.data.clone());

        let iterations = n - (if m == n { 1 } else { 0 });
        for i in 0..iterations {
            let mut h = Matrix::eye(m);
            let sub_a = temp_a.get_sub_matrix(i, m - 1, i, i);
            let sub_h = self.make_householder(&sub_a);

            h.set_sub_matrix(i, i, &sub_h);
            // Reassigning Q and temp_a follows the TS logic
            q = q.multiply(&h);
            temp_a = h.multiply(&temp_a);
        }

        QRResult { q, r: temp_a }
    }

    fn make_householder(&self, a: &Matrix) -> Matrix {
        let m = a.rows;
        let mut v = vec![0.0; m];
        let norm = a.norm();
        let sign = if a.data[0][0] >= 0.0 { 1.0 } else { -1.0 };

        let divisor = a.data[0][0] + sign * norm;
        for i in 0..m {
            v[i] = a.data[i][0] / divisor;
        }
        v[0] = 1.0;

        let v_matrix = Matrix::new(vec![v.clone()]);
        let mut h = Matrix::eye(m);
        let mut vv_t = v_matrix.transpose().multiply(&v_matrix);

        let v_t_v: f64 = v.iter().map(|val| val * val).sum();
        vv_t.scalar_multiply(2.0 / v_t_v);
        h.subtract(&vv_t);

        h
    }

    fn polyfit(&self, x: &[f64], y: &[f64], n: usize) -> Vec<f64> {
        let m = x.len(); // Fixed: .len() instead of .length()
        let mut a_data = vec![vec![0.0; n + 1]; m];
        for i in 0..m {
            for j in 0..=n {
                a_data[i][j] = x[i].powi(j as i32);
            }
        }
        let a = Matrix::new(a_data);
        let b = Matrix::new(vec![y.to_vec()]).transpose();
        self.lsqr(&a, &b)
    }

    fn lsqr(&self, a: &Matrix, b: &Matrix) -> Vec<f64> {
        let qr_result = self.qr(a);
        let n = qr_result.r.cols;

        let r_sub = qr_result.r.get_sub_matrix(0, n - 1, 0, n - 1);
        let q_t_b = qr_result.q.transpose().multiply(b);
        let q_t_b_sub = q_t_b.get_sub_matrix(0, n - 1, 0, 0);

        self.solve(&r_sub, &q_t_b_sub)
    }

    fn solve(&self, a: &Matrix, b: &Matrix) -> Vec<f64> {
        let n = a.rows;
        let mut x = vec![0.0; n];

        for i in (0..n).rev() {
            let mut sum = 0.0;
            for j in (i + 1)..n {
                sum += a.data[i][j] * x[j];
            }
            x[i] = (b.data[i][0] - sum) / a.data[i][i];
        }

        x
    }

    fn run(&self) {
        let a_data = vec![
            vec![12.0, -51.0, 4.0],
            vec![6.0, 167.0, -68.0],
            vec![-4.0, 24.0, -41.0],
        ];
        let a = Matrix::new(a_data);
        let result = self.qr(&a);

        println!("q:");
        result.q.print();
        println!("r:");
        result.r.print();

        let x = vec![0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0];
        let y = vec![
            1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0,
        ];

        println!("\npolyfit:");
        let coefficients = self.polyfit(&x, &y, 2);
        let formatted_coeffs: Vec<String> =
            coefficients.iter().map(|c| fmt(*c)).collect();
        println!("[{}]", formatted_coeffs.join(" "));
    }
}

fn main() {
    let app = QRDecomposition;
    app.run();
}
