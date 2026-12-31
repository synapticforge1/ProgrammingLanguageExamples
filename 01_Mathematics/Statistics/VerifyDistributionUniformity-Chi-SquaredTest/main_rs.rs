---
[dependencies]
---
// Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): a probability below 0 prints as 0.0000: the step sum of the integral comes out slightly too large, which gives -1.5e-08 (printed as -0.0000) for the second data set. Changed: the data set (whole numbers) and the two spaces after "uniform?" print as main_py.py prints them.
use std::sync::OnceLock;

/// Spouge's approximation coefficients cache
static C_CACHE: OnceLock<Vec<f64>> = OnceLock::new();

fn gamma_spounge(z: f64) -> f64 {
    let a = 12;

    // Initialize coefficients once
    let c = C_CACHE.get_or_init(|| {
        let mut coeffs = Vec::with_capacity(a);
        let mut k1_factrl = 1.0;
        coeffs.push((2.0 * std::f64::consts::PI).sqrt());

        for k in 1..a {
            let val = ((a - k) as f64).powf(k as f64 - 0.5) * ((a - k) as f64).exp() / k1_factrl;
            coeffs.push(val);
            k1_factrl *= -(k as f64);
        }
        coeffs
    });

    let mut accm = c[0];
    for k in 1..a {
        accm += c[k] / (z + k as f64);
    }

    accm *= (-(z + a as f64)).exp() * (z + a as f64).powf(z + 0.5);
    accm / z
}

fn gamma_inc_q(a: f64, x: f64) -> f64 {
    let a1 = a - 1.0;
    let a2 = a - 2.0;

    let f0 = |t: f64| t.powf(a1) * (-t).exp();
    let df0 = |t: f64| (a1 - t) * t.powf(a2) * (-t).exp();

    let mut y = a1;
    // Porting the TS logic: finding the lower bound for integration
    while f0(y) * (x - y) > 2.0e-8 && y < x {
        y += 0.3;
    }
    if y > x {
        y = x;
    }

    let h = 3.0e-4;
    let n = (y / h).floor() as usize;
    let hh = 0.5 * h;

    // Numerical integration (Trapezoidal-ish rule from original source)
    let gamax: f64 = (0..n)
        .map(|j| h * j as f64)
        .map(|t| f0(t) + hh * df0(t))
        .sum::<f64>()
        * h;

    gamax / gamma_spounge(a)
}

fn chi2_uniform_distance(data_set: &[f64]) -> f64 {
    let sum: f64 = data_set.iter().sum();
    let expected = sum / data_set.len() as f64;

    data_set
        .iter()
        .map(|&d| {
            let diff = d - expected;
            diff * diff
        })
        .sum::<f64>()
        / expected
}

fn chi2_probability(dof: f64, distance: f64) -> f64 {
    1.0 - gamma_inc_q(0.5 * dof, 0.5 * distance)
}

fn chi2_is_uniform(data_set: &[f64], significance: f64) -> bool {
    let dof = (data_set.len() - 1) as f64;
    let dist = chi2_uniform_distance(data_set);
    chi2_probability(dof, dist) > significance
}

fn main() {
    let dset1 = vec![199809.0, 200665.0, 199607.0, 200270.0, 199649.0];
    let dset2 = vec![522573.0, 244456.0, 139979.0, 71531.0, 21461.0];

    for ds in vec![dset1, dset2] {
        println!("Data set: {:?}", ds.iter().map(|&d| d as i64).collect::<Vec<_>>());
        let dof = (ds.len() - 1) as f64;
        let distance = chi2_uniform_distance(&ds);
        let prob = chi2_probability(dof, distance);

        println!("dof: {} distance: {:.4}", dof, distance);
        println!("probability: {:.4}", prob.max(0.0));

        let is_uniform = if chi2_is_uniform(&ds, 0.05) {
            "Yes"
        } else {
            "No"
        };
        println!("uniform?  {}", is_uniform);
    }
}
