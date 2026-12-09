---
[dependencies]
---
#[derive(Debug)]
struct Point<T> {x: T, y: T}

impl<T> Point<T> {
    fn new(x: T, y: T) -> Self {Point{x, y}}
}

fn main() {
    let p = Point::new(1.0, 2.5); // p is of type Point<f64>
    println!("x={}, y={}", p.x, p.y);
}