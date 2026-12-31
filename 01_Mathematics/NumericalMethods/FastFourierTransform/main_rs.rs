---
[dependencies]
---
// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::f64::consts::PI;

#[derive(Debug, Clone, Copy)]
struct Complex {
    real: f64,
    imag: f64,
}

impl Complex {
    fn new(real: f64, imag: f64) -> Self {
        Self { real, imag }
    }

    fn plus(&self, other: Complex) -> Complex {
        Complex::new(self.real + other.real, self.imag + other.imag)
    }

    fn minus(&self, other: Complex) -> Complex {
        Complex::new(self.real - other.real, self.imag - other.imag)
    }

    fn times(&self, other: Complex) -> Complex {
        Complex::new(
            self.real * other.real - self.imag * other.imag,
            self.real * other.imag + self.imag * other.real,
        )
    }

    fn abs(&self) -> f64 {
        (self.real * self.real + self.imag * self.imag).sqrt()
    }
}

fn fft(x: Vec<f64>) -> Vec<Complex> {
    let n = x.len();
    if n <= 1 {
        return x.into_iter().map(|val| Complex::new(val, 0.0)).collect();
    }

    // Split into even and odd indices
    let even_vals: Vec<f64> = x.iter().step_by(2).copied().collect();
    let odd_vals: Vec<f64> = x.iter().skip(1).step_by(2).copied().collect();

    let even = fft(even_vals);
    let odd = fft(odd_vals);

    let mut results = vec![Complex::new(0.0, 0.0); n];

    for k in 0..n / 2 {
        let angle = -2.0 * PI * (k as f64) / (n as f64);
        let t = Complex::new(angle.cos(), angle.sin()).times(odd[k]);

        results[k] = even[k].plus(t);
        results[k + n / 2] = even[k].minus(t);
    }

    results
}

fn main() {
    let input = vec![1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0];
    let result = fft(input);

    let output: Vec<String> = result.iter().map(|c| format!("{:.3}", c.abs())).collect();

    println!("{}", output.join(" "));
}
