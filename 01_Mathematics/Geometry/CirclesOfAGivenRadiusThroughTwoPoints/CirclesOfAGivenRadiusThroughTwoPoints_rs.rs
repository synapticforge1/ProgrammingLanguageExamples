//use std::f64::consts::PI;
use std::f64;

#[derive(Debug, Clone, Copy, PartialEq)]
struct Pt {
    x: f64,
    y: f64,
}

#[allow(dead_code)]
#[derive(Debug, Clone, Copy)]
struct Circle {
    x: f64,
    y: f64,
    r: f64,
}

fn circles_from_p1p2r(p1: Pt, p2: Pt, r: f64) -> Result<(Circle, Circle), &'static str> {
    if r == 0.0 {
        return Err("radius of zero");
    }
    if p1 == p2 {
        return Err("coincident points gives infinite number of Circles");
    }

    let dx = p2.x - p1.x;
    let dy = p2.y - p1.y;

    let q = f64::sqrt(dx.powi(2) + dy.powi(2));
    if q > 2.0 * r {
        return Err("separation of points > diameter");
    }

    let x3 = (p1.x + p2.x) / 2.0;
    let y3 = (p1.y + p2.y) / 2.0;

    let d = f64::sqrt(r.powi(2) - (q / 2.0).powi(2));

    let c1 = Circle {
        x: x3 - d * dy / q,
        y: y3 + d * dx / q,
        r: r.abs(),
    };

    let c2 = Circle {
        x: x3 + d * dy / q,
        y: y3 - d * dx / q,
        r: r.abs(),
    };

    Ok((c1, c2))
}

fn main() {
    let test_cases = [
        (Pt { x: 0.1234, y: 0.9876 }, Pt { x: 0.8765, y: 0.2345 }, 2.0),
        (Pt { x: 0.0000, y: 2.0000 }, Pt { x: 0.0000, y: 0.0000 }, 1.0),
        (Pt { x: 0.1234, y: 0.9876 }, Pt { x: 0.1234, y: 0.9876 }, 2.0),
        (Pt { x: 0.1234, y: 0.9876 }, Pt { x: 0.8765, y: 0.2345 }, 0.5),
        (Pt { x: 0.1234, y: 0.9876 }, Pt { x: 0.1234, y: 0.9876 }, 0.0),
    ];

    for (p1, p2, r) in test_cases.iter() {
        println!("Through points:\n  {:?},\n  {:?}\n  and radius {}\nYou can construct the following circles:", p1, p2, r);
        match circles_from_p1p2r(*p1, *p2, *r) {
            Ok((c1, c2)) => println!("  {:?}\n  {:?}\n", c1, c2),
            Err(e) => println!("  ERROR: {}\n", e),
        }
    }
}