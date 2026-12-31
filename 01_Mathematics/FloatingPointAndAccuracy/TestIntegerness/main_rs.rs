---
[dependencies]
---
// Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints True/False like main_py.py (which decides expected_output.txt, D5), not Rust true/false.
#![allow(dead_code)] // Silences the warnings about unused fields/variants

#[derive(Debug)]
struct Complex {
    real: f64,
    imag: f64,
}

impl Complex {
    fn new(real: f64, imag: f64) -> Self {
        Self { real, imag }
    }
}

enum Numeric {
    Int(i128),
    Float(f64),
    Comp(Complex),
}

fn is_int(n: &Numeric) -> bool {
    match n {
        Numeric::Int(_) => true, // bigints are always integers
        Numeric::Float(f) => f.is_finite() && f.fract() == 0.0, // check finite and integer
        Numeric::Comp(c) => {
            // Complex is int if imag is 0 and real is a finite integer
            c.imag == 0.0 && c.real.is_finite() && c.real.fract() == 0.0
        }
    }
}

fn py(b: bool) -> &'static str {
    if b { "True" } else { "False" }
}

fn main() {
    // 1. The Mapping Test
    let inputs = vec![
        Numeric::Float(1.0),
        Numeric::Float(2.0),
        Numeric::Comp(Complex::new(3.0, 0.0)),
        Numeric::Float(4.1),
        Numeric::Comp(Complex::new(3.0, 4.0)),
        Numeric::Comp(Complex::new(5.6, 0.0)),
    ];
    let results: Vec<&str> = inputs.iter().map(|n| py(is_int(n))).collect();
    println!("[{}]", results.join(", "));

    // 2. Individual Test Cases (Matching your Deno output exactly)
    println!("{}", py(is_int(&Numeric::Float(25.000000))));        // true
    println!("{}", py(is_int(&Numeric::Float(24.999999))));        // false
    println!("{}", py(is_int(&Numeric::Float(25.000100))));        // false
    println!("{}", py(is_int(&Numeric::Float(-2.1e120))));         // true
    println!("{}", py(is_int(&Numeric::Float(-5e-2))));            // false
    println!("{}", py(is_int(&Numeric::Float(f64::NAN))));          // false
    println!("{}", py(is_int(&Numeric::Float(f64::INFINITY))));     // false
    println!("{}", py(is_int(&Numeric::Comp(Complex::new(5.0, 0.0))))); // true
    println!("{}", py(is_int(&Numeric::Comp(Complex::new(5.0, -5.0))))); // false
}