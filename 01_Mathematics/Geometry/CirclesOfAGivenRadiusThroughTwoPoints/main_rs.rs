---
[dependencies]
---
#[derive(Debug, Clone, Copy)]
struct Pt {
    x: f64,
    y: f64,
}

#[derive(Debug, Clone, Copy)]
struct Circle {
    x: f64,
    y: f64,
    r: f64,
}

fn circles_from_p1p2r(p1: Pt, p2: Pt, r: f64) -> Result<(Circle, Circle), String> {
    if r == 0.0 {
        return Err("radius of zero".to_string());
    }
    let x1 = p1.x; let y1 = p1.y;
    let x2 = p2.x; let y2 = p2.y;
    if x1 == x2 && y1 == y2 {
        return Err("coincident points gives infinite number of Circles".to_string());
    }

    let dx = x2 - x1;
    let dy = y2 - y1;
    let q = (dx * dx + dy * dy).sqrt();
    if q > 2.0 * r {
        return Err("separation of points > diameter".to_string());
    }

    let x3 = (x1 + x2) / 2.0;
    let y3 = (y1 + y2) / 2.0;
    let d = (r * r - (q / 2.0) * (q / 2.0)).sqrt();

    let c1 = Circle { x: x3 - d * dy / q, y: y3 + d * dx / q, r: r.abs() };
    let c2 = Circle { x: x3 + d * dy / q, y: y3 - d * dx / q, r: r.abs() };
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

    for &(p1, p2, r) in &test_cases {
        println!("Through points:\n  {{x: {}, y: {}}},\n  {{x: {}, y: {}}}\n  and radius {}\nYou can construct the following circles:",
                 p1.x, p1.y, p2.x, p2.y, r);
        match circles_from_p1p2r(p1, p2, r) {
            Ok((c1, c2)) => {
                println!("  {{x: {}, y: {}, r: {}}}",
                         c1.x, c1.y, c1.r);
                println!("  {{x: {}, y: {}, r: {}}}\n",
                         c2.x, c2.y, c2.r);
            }
            Err(msg) => println!("  ERROR: {}\n", msg),
        }
    }
}