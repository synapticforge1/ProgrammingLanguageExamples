---
[dependencies]
gauss-quad = "0.2"
---
// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: trailing zeros are dropped, as main_py.py's .10g does (19.853692, not 19.85369200).

fn leggauss(n: usize) -> (Vec<f64>, Vec<f64>) {
    let mut nodes = vec![0.0; n];
    let mut weights = vec![0.0; n];
    let m = (n + 1) / 2;
    let n_f = n as f64;

    for i in 1..=m {
        let mut z = (std::f64::consts::PI * (i as f64 - 0.25) / (n_f + 0.5)).cos();
        let mut pp; // Just declare, don't initialize to 0.0
        
        loop {
            let mut p1 = 1.0;
            let mut p2 = 0.0;
            for j in 1..=n {
                let p3 = p2;
                p2 = p1;
                let j_f = j as f64;
                p1 = ((2.0 * j_f - 1.0) * z * p2 - (j_f - 1.0) * p3) / j_f;
            }
            pp = n_f * (z * p1 - p2) / (z * z - 1.0);
            let z1 = z;
            z = z1 - p1 / pp;
            if (z - z1).abs() <= 1e-15 { break; }
        }

        let w = 2.0 / ((1.0 - z * z) * pp * pp);
        nodes[i - 1] = -z;
        nodes[n - i] = z;
        weights[i - 1] = w;
        weights[n - i] = w;
    }
    (nodes, weights)
}

fn main() {
    let domain = [-3.0, 3.0];
    let s = (domain[1] - domain[0]) / 2.0;
    let a = (domain[1] + domain[0]) / 2.0;

    for d in 3..10 {
        let (nodes, weights) = leggauss(d);
        let res: f64 = nodes.iter().zip(weights.iter())
            .map(|(&x, &w)| w * (s * x + a).exp())
            .sum::<f64>() * s;
        
        // This rounds to 8 decimal places, resulting in 10 significant digits
        println!("{}   {}", d, format!("{:.8}", res).trim_end_matches('0'));
    }
}