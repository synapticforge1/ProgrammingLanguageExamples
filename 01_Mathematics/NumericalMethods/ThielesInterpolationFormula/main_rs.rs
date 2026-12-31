---
[dependencies]
---
// Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): prints 10 decimals instead of 15: reciprocal differences magnify rounding, so one last-bit difference between math libraries can change the later ones.
struct Thiele {
    x: Vec<f64>,
    y: Vec<f64>,
    rho0: Vec<f64>,
}

impl Thiele {
    fn new(x: Vec<f64>, y: Vec<f64>) -> Self {
        let n = y.len();
        // Initialize the reciprocal difference table
        let mut rho: Vec<Vec<f64>> = vec![vec![0.0; n]; n];

        // Level 0: ρ(x_i) = y_i
        for i in 0..n {
            rho[i][0] = y[i];
        }

        // Level 1
        for i in 0..n - 1 {
            rho[i][1] = (x[i] - x[i + 1]) / (rho[i][0] - rho[i + 1][0]);
        }

        // Levels 2 through n-1
        for i in 2..n {
            for j in 0..n - i {
                rho[j][i] =
                    (x[j] - x[j + i]) / (rho[j][i - 1] - rho[j + 1][i - 1]) + rho[j + 1][i - 2];
            }
        }

        // We only need the top row of the table for the continued fraction
        let rho0 = rho[0].clone();

        Thiele { x, y, rho0 }
    }

    fn interpolate(&self, xin: f64) -> f64 {
        let mut a = 0.0;
        let n = self.rho0.len();

        // Evaluate continued fraction from bottom-up
        for i in (2..n).rev() {
            a = (xin - self.x[i - 1]) / (self.rho0[i] - self.rho0[i - 2] + a);
        }

        self.y[0] + (xin - self.x[0]) / (self.rho0[1] + a)
    }
}

fn main() {
    // Task 1: Build 32 row trig table
    let x_val: Vec<f64> = (0..32).map(|i| i as f64 * 0.05).collect();
    let t_sin: Vec<f64> = x_val.iter().map(|&x| x.sin()).collect();
    let t_cos: Vec<f64> = x_val.iter().map(|&x| x.cos()).collect();
    let t_tan: Vec<f64> = x_val.iter().map(|&x| x.tan()).collect();

    // Task 2: Define inverses (interpolators)
    // Note: We swap x and y because we are approximating the inverse function
    let i_sin = Thiele::new(t_sin, x_val.clone());
    let i_cos = Thiele::new(t_cos, x_val.clone());
    let i_tan = Thiele::new(t_tan, x_val);

    // Task 3: Demonstrate identities (Approximating Pi)
    println!("{:.10}", 6.0 * i_sin.interpolate(0.5));
    println!("{:.10}", 3.0 * i_cos.interpolate(0.5));
    println!("{:.10}", 4.0 * i_tan.interpolate(1.0));
}
