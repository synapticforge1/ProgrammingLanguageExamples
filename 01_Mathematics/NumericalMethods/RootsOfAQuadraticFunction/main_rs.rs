---
[dependencies]
---
// Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): whole numbers print with ".0", 1e-9 prints as 1e-09, and a negative imaginary part prints as "+ -0.5i" instead of "- 0.5i". Changed (D74): each number prints rounded to 14 significant digits (num), because the last digits depend on which form of the formula a language uses.
use std::fmt;

// 14 significant digits (D74) in the shortest form, written like Python's repr (two exponent digits)
fn num(x: f64) -> String {
    let s = format!("{:?}", format!("{:.13e}", x).parse::<f64>().unwrap());
    match s.split_once("e-") {
        Some((m, e)) if e.len() == 1 => format!("{}e-0{}", m, e),
        _ => s,
    }
}

#[derive(Debug, Clone, Copy, PartialEq)]
struct Complex {
    r: f64,
    i: f64,
}

impl Complex {
    fn new(r: f64, i: f64) -> Self {
        Self { r, i }
    }
}

impl fmt::Display for Complex {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        if self.i == 0.0 {
            write!(f, "{}", num(self.r))
        } else if self.r == 0.0 {
            write!(f, "{}i", num(self.i))
        } else {
            write!(f, "{} + {}i", num(self.r), num(self.i))
        }
    }
}

enum RootType {
    Real(f64),
    Complex(Complex),
}

impl fmt::Display for RootType {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            RootType::Real(val) => write!(f, "{}", num(*val)),
            RootType::Complex(val) => write!(f, "{}", val),
        }
    }
}

struct Solution {
    x1: RootType,
    x2: RootType,
}

impl Solution {
    fn new(x1: RootType, x2: RootType) -> Self {
        Self { x1, x2 }
    }
}

impl fmt::Display for Solution {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        // Simple equality check for display logic
        let equal = match (&self.x1, &self.x2) {
            (RootType::Real(a), RootType::Real(b)) => a == b,
            _ => false, // Complex roots in this logic are always conjugates, so not equal
        };

        if equal {
            write!(f, "X1,2 = {}", self.x1)
        } else {
            write!(f, "X1 = {}, X2 = {}", self.x1, self.x2)
        }
    }
}

struct Equation {
    a: f64,
    b: f64,
    c: f64,
}

impl Equation {
    fn new(a: f64, b: f64, c: f64) -> Self {
        Self { a, b, c }
    }

    fn solve(&self) -> Solution {
        let _2a = self.a + self.a;
        let d = self.b * self.b - 4.0 * self.a * self.c; // discriminant

        if d < 0.0 {
            let r = -self.b / _2a;
            let i = (-d).sqrt() / _2a;
            Solution::new(
                RootType::Complex(Complex::new(r, i)),
                RootType::Complex(Complex::new(r, -i)),
            )
        } else {
            // Numerical stability approach:
            // avoid calculating -b +/- sqrt(d) to prevent subtractive cancellation
            let r_val = if self.b < 0.0 {
                (-self.b + d.sqrt()) / _2a
            } else {
                (-self.b - d.sqrt()) / _2a
            };

            Solution::new(
                RootType::Real(r_val),
                RootType::Real(self.c / (self.a * r_val)),
            )
        }
    }
}

impl fmt::Display for Equation {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "Equation({}, {}, {})", num(self.a), num(self.b), num(self.c))
    }
}

fn main() {
    let equations = vec![
        Equation::new(1.0, 22.0, -1323.0), // two distinct real roots
        Equation::new(6.0, -23.0, 20.0),   // with a != 1.0
        Equation::new(1.0, -1.0e9, 1.0),   // with one root near zero
        Equation::new(1.0, 2.0, 1.0),      // one real root (double root)
        Equation::new(1.0, 0.0, 1.0),      // two imaginary roots
        Equation::new(1.0, 1.0, 1.0),      // two complex roots
    ];

    for eq in equations {
        println!("{}\n{}", eq, eq.solve());
    }
}
