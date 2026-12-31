---
[dependencies]
---
// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): Vector(slope=..., length=...). Changed (D74): slope and length are rounded to 14 significant digits (fmt), because the last digits depend on the platform math library.
use std::cell::Cell;

// 14 significant digits (D74), printed in the shortest form with a ".0" on whole numbers, like Python repr
fn fmt(x: f64) -> String {
    format!("{:?}", format!("{:.13e}", x).parse::<f64>().unwrap())
}

// A simple standalone function for the hypotenuse
fn hypotenuse(leg: f64, other_leg: f64) -> f64 {
    (leg.powi(2) + other_leg.powi(2)).sqrt()
}

struct Vector {
    slope: f64,
    length: f64,
    // We use Cell for internal mutability to allow "lazy loading"
    // inside immutable getter-like methods.
    angle_cache: Cell<Option<f64>>,
    x_cache: Cell<Option<f64>>,
    y_cache: Cell<Option<f64>>,
}

impl Vector {
    fn new(slope: f64, length: f64) -> Self {
        Self {
            slope,
            length,
            angle_cache: Cell::new(None),
            x_cache: Cell::new(None),
            y_cache: Cell::new(None),
        }
    }

    fn angle(&self) -> f64 {
        if let Some(val) = self.angle_cache.get() {
            return val;
        }
        let val = self.slope.atan();
        self.angle_cache.set(Some(val));
        val
    }

    fn x(&self) -> f64 {
        if let Some(val) = self.x_cache.get() {
            return val;
        }
        let val = self.length * self.angle().sin();
        self.x_cache.set(Some(val));
        val
    }

    fn y(&self) -> f64 {
        if let Some(val) = self.y_cache.get() {
            return val;
        }
        let val = self.length * self.angle().cos();
        self.y_cache.set(Some(val));
        val
    }

    fn add(&self, other: &Vector) -> Vector {
        let new_x = self.x() + other.x();
        let new_y = self.y() + other.y();
        let new_length = hypotenuse(new_x, new_y);
        let new_slope = new_y / new_x;
        Vector::new(new_slope, new_length)
    }

    fn negate(&self) -> Vector {
        Vector::new(self.slope, -self.length)
    }

    fn subtract(&self, other: &Vector) -> Vector {
        self.add(&other.negate())
    }

    fn multiply(&self, scalar: f64) -> Vector {
        Vector::new(self.slope, self.length * scalar)
    }

    fn divide(&self, scalar: f64) -> Vector {
        self.multiply(1.0 / scalar)
    }
}

// Implementing Display for "toString" functionality
impl std::fmt::Display for Vector {
    fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result {
        write!(f, "Vector(slope={}, length={})", fmt(self.slope), fmt(self.length))
    }
}

fn main() {
    let v1 = Vector::new(1.0, 1.0);

    println!("Pretty print:");
    println!("{}", v1);
    println!();

    println!("Addition:");
    let v2 = v1.add(&v1);
    println!("{}", v2);
    println!();

    println!("Subtraction:");
    println!("{}", v2.subtract(&v1));
    println!();

    println!("Multiplication:");
    println!("{}", v1.multiply(2.0));
    println!();

    println!("Division:");
    println!("{}", v2.divide(2.0));
}
