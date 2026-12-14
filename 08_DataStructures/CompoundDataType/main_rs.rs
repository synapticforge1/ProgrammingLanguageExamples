---
[dependencies]
---
// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
#[derive(Debug)]
struct Point<T> {x: T, y: T}

impl<T> Point<T> {
    fn new(x: T, y: T) -> Self {Point{x, y}}
}

fn main() {
    let p = Point::new(1.0, 2.5); // p is of type Point<f64>
    println!("x={:?}, y={:?}", p.x, p.y);
}