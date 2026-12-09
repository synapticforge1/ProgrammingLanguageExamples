---
[dependencies]
---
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
    let results: Vec<bool> = inputs.iter().map(is_int).collect();
    println!("{:?}", results); 

    // 2. Individual Test Cases (Matching your Deno output exactly)
    println!("{}", is_int(&Numeric::Float(25.000000)));        // true
    println!("{}", is_int(&Numeric::Float(24.999999)));        // false
    println!("{}", is_int(&Numeric::Float(25.000100)));        // false
    println!("{}", is_int(&Numeric::Float(-2.1e120)));         // true
    println!("{}", is_int(&Numeric::Float(-5e-2)));            // false
    println!("{}", is_int(&Numeric::Float(f64::NAN)));          // false
    println!("{}", is_int(&Numeric::Float(f64::INFINITY)));     // false
    println!("{}", is_int(&Numeric::Comp(Complex::new(5.0, 0.0)))); // true
    println!("{}", is_int(&Numeric::Comp(Complex::new(5.0, -5.0)))); // false
}