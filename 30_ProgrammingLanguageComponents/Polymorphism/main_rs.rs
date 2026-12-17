// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A trait gives the polymorphic print; Clone is the copy constructor, assignment moves or copies a value, and the destructor is the automatic Drop.
trait Shape {
    fn print(&self);
}

#[derive(Clone, Debug, Default, PartialEq)]
struct Point {
    x: f64,
    y: f64,
}

impl Point {
    fn new(x: f64, y: f64) -> Point {
        Point { x, y }
    }
    fn x(&self) -> f64 {
        self.x
    }
    fn y(&self) -> f64 {
        self.y
    }
    fn set_x(&mut self, x: f64) {
        self.x = x;
    }
    fn set_y(&mut self, y: f64) {
        self.y = y;
    }
}

impl Shape for Point {
    fn print(&self) {
        println!("<Point x: {:.6} y: {:.6}>", self.x, self.y);
    }
}

#[derive(Clone, Debug, PartialEq)]
struct Circle {
    center: Point,
    radius: f64,
}

impl Circle {
    fn new(x: f64, y: f64, radius: f64) -> Circle {
        Circle { center: Point::new(x, y), radius }
    }
    fn from_point(p: &Point, radius: f64) -> Circle {
        Circle { center: p.clone(), radius }
    }
    fn set_x(&mut self, x: f64) {
        self.center.set_x(x);
    }
    fn radius(&self) -> f64 {
        self.radius
    }
    fn set_radius(&mut self, r: f64) {
        self.radius = r;
    }
}

impl Default for Circle {
    fn default() -> Circle {
        Circle::new(0.0, 0.0, 1.0)
    }
}

impl Shape for Circle {
    fn print(&self) {
        println!("<Circle x: {:.6} y: {:.6} radius: {:.6}>", self.center.x(), self.center.y(), self.radius());
    }
}

fn main() {
    let list: Vec<Box<dyn Shape>> = vec![
        Box::new(Point::default()),
        Box::new(Point::new(3.0, 4.0)),
        Box::new(Point::new(0.0, 4.0)),
        Box::new(Point::new(3.0, 0.0)),
        Box::new(Circle::default()),
        Box::new(Circle::new(3.0, 4.0, 1.0)),
        Box::new(Circle::new(3.0, 4.0, 7.0)),
        Box::new(Circle::new(0.0, 0.0, 10.0)),
        Box::new(Circle::new(127.0, 0.0, 1.0)),
    ];
    for q in &list {
        q.print();
    }
    let mut p = Point::new(1.25, 3.87);
    p.print();
    p.set_x(10.81);
    p.print();
    let mut c = Circle::from_point(&p, 21.4);
    c.print();
    c.set_x(1.0);
    c.print();
    let copy = c.clone();
    assert_eq!(copy, c);
    c.set_radius(0.5);
    assert_ne!(copy, c);
}
