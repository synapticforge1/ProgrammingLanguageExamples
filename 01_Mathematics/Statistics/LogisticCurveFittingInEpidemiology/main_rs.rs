---
[dependencies]
levenberg-marquardt = "0.13"
nalgebra = "0.32"
---
// Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): the covariance is printed with 4 significant digits, because its later digits depend on the optimiser.
use levenberg_marquardt::{LeastSquaresProblem, LevenbergMarquardt};
use nalgebra::{DMatrix, DVector, Dyn};

struct LogisticFit {
    t: DVector<f64>,
    y: DVector<f64>,
    n0: f64,
    k: f64,
    r: f64,
}

impl LeastSquaresProblem<f64, Dyn, Dyn> for LogisticFit {
    type ParameterStorage = nalgebra::VecStorage<f64, Dyn, nalgebra::U1>;
    type ResidualStorage = nalgebra::VecStorage<f64, Dyn, nalgebra::U1>;
    type JacobianStorage = nalgebra::VecStorage<f64, Dyn, Dyn>;

    fn set_params(&mut self, params: &DVector<f64>) { self.r = params[0]; }
    fn params(&self) -> DVector<f64> { DVector::from_element(1, self.r) }

    fn residuals(&self) -> Option<DVector<f64>> {
        let mut res = DVector::zeros(self.t.len());
        for i in 0..self.t.len() {
            let exp_rt = (self.r * self.t[i]).exp();
            let pred = (self.n0 * exp_rt) / (1.0 + self.n0 * (exp_rt - 1.0) / self.k);
            res[i] = self.y[i] - pred;
        }
        Some(res)
    }

    fn jacobian(&self) -> Option<DMatrix<f64>> {
        let mut jac = DMatrix::zeros(self.t.len(), 1);
        for i in 0..self.t.len() {
            let t = self.t[i];
            let exp_rt = (self.r * t).exp();
            let denom = 1.0 + (self.n0 / self.k) * (exp_rt - 1.0);
            // Partial derivative of f w.r.t r
            let df_dr = (self.n0 * t * exp_rt * (1.0 - self.n0 / self.k)) / (denom.powi(2));
            jac[(i, 0)] = -df_dr; // Residuals are (y - f(x)), so Jacobian is -df/dr
        }
        Some(jac)
    }
}

fn main() {
    let y_data = vec![
        27.0, 27.0, 27.0, 44.0, 44.0, 59.0, 59.0, 59.0, 59.0, 59.0, 59.0, 59.0, 59.0, 60.0, 60.0,
        61.0, 61.0, 66.0, 83.0, 219.0, 239.0, 392.0, 534.0, 631.0, 897.0, 1350.0, 2023.0, 2820.0,
        4587.0, 6067.0, 7823.0, 9826.0, 11946.0, 14554.0, 17372.0, 20615.0, 24522.0, 28273.0,
        31491.0, 34933.0, 37552.0, 40540.0, 43105.0, 45177.0, 60328.0, 64543.0, 67103.0, 69265.0,
        71332.0, 73327.0, 75191.0, 75723.0, 76719.0, 77804.0, 78812.0, 79339.0, 80132.0, 80995.0,
        82101.0, 83365.0, 85203.0, 87024.0, 89068.0, 90664.0, 93077.0, 95316.0, 98172.0, 102133.0,
        105824.0, 109695.0, 114232.0, 118610.0, 125497.0, 133852.0, 143227.0, 151367.0, 167418.0,
        180096.0, 194836.0, 213150.0, 242364.0, 271106.0, 305117.0, 338133.0, 377918.0, 416845.0,
        468049.0, 527767.0, 591704.0, 656866.0, 715353.0, 777796.0, 851308.0, 928436.0, 1000249.0,
        1082054.0, 1174652.0,
    ];
    let n_len = y_data.len();
    let t_data: Vec<f64> = (0..n_len).map(|i| i as f64).collect();

    let problem = LogisticFit {
        t: DVector::from_vec(t_data),
        y: DVector::from_vec(y_data),
        n0: 27.0,
        k: 7_800_000_000.0,
        r: 0.5,
    };

    let (result, _) = LevenbergMarquardt::new().minimize(problem);
    
    // Covariance = (J^T * J)^-1 * (SSE / (n - p))
    let jac = result.jacobian().unwrap();
    let jt_j = &jac.transpose() * &jac;
    let inv_jt_j = jt_j.pseudo_inverse(1e-15).unwrap();
    
    let res = result.residuals().unwrap();
    let sse = res.dot(&res);
    let reduced_chi_sq = sse / (n_len as f64 - 1.0);
    let cov = inv_jt_j[(0,0)] * reduced_chi_sq;

    // Note (Rust): {:e} writes e-8 where C and Python write e-08, so the zero is added.
    println!("The r for the world Covid-19 data is: [{:.8}] , with covariance of [[{}]]", 
             result.r, format!("{:.3e}", cov).replace("e-", "e-0"));
    println!("The calculated R0 is then [{:.7}]", (12.0 * result.r).exp());
}