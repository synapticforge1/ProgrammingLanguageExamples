---
[dependencies]
---
use std::fmt;

#[allow(dead_code)]
#[derive(Debug, Clone, Copy)]
struct I {
    value: f64,
    delta: f64,
}

impl I {
    fn new(value: f64, delta: f64) -> Self {
        Self {
            value,
            delta: delta.abs(),
        }
    }

    #[allow(dead_code)]
    fn reciprocal(&self) -> Self {
        Self::new(1.0 / self.value, self.delta / self.value.powi(2))
    }

    fn powf(&self, c: f64) -> Self {
        let f = self.value.powf(c);
        // Matches Python: f * c * (delta / value)
        Self::new(f, f * c * (self.delta / self.value))
    }
}

impl fmt::Display for I {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        // Formats to match Python's float repr (100.0 instead of 100)
        let v_str = if self.value.fract() == 0.0 {
            format!("{:.1}", self.value)
        } else {
            self.value.to_string()
        };
        let d_str = if self.delta.fract() == 0.0 {
            format!("{:.1}", self.delta)
        } else {
            self.delta.to_string()
        };
        write!(f, "I(value={}, delta={})", v_str, d_str)
    }
}

impl std::ops::Add<I> for I {
    type Output = Self;
    fn add(self, other: Self) -> Self {
        Self::new(
            self.value + other.value,
            (self.delta.powi(2) + other.delta.powi(2)).sqrt(),
        )
    }
}

impl std::ops::Sub<I> for I {
    type Output = Self;
    fn sub(self, other: Self) -> Self {
        Self::new(
            self.value - other.value,
            (self.delta.powi(2) + other.delta.powi(2)).sqrt(),
        )
    }
}

fn distance(p1: (I, I), p2: (I, I)) -> I {
    let dx = p1.0 - p2.0;
    let dy = p1.1 - p2.1;
    (dx.powf(2.0) + dy.powf(2.0)).powf(0.5)
}

fn main() {
    let x1 = I::new(100.0, 1.1);
    let x2 = I::new(200.0, 2.2);
    let y1 = I::new(50.0, 1.2);
    let y2 = I::new(100.0, 2.3);

    let p1 = (x1, y1);
    let p2 = (x2, y2);
    let dist = distance(p1, p2);

    println!("Distance between points");
    println!("  p1: ({}, {})", p1.0, p1.1);
    println!("  and p2: ({}, {})", p2.0, p2.1);
    println!("  = {}", dist);
}
