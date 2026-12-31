---
[dependencies]
---
// Rosetta Code: Convex hull - https://rosettacode.org/wiki/Convex_hull
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::cmp::Ordering;

#[derive(Clone, Copy)]
struct Point {
    x: i32,
    y: i32,
}

impl PartialEq for Point {
    fn eq(&self, other: &Self) -> bool {
        self.x == other.x && self.y == other.y
    }
}

impl Eq for Point {}

impl Ord for Point {
    fn cmp(&self, other: &Self) -> Ordering {
        self.x.cmp(&other.x)
    }
}

impl PartialOrd for Point {
    fn partial_cmp(&self, other: &Self) -> Option<Ordering> {
        Some(self.cmp(other))
    }
}

impl std::fmt::Display for Point {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "({}, {})", self.x, self.y)
    }
}

fn convex_hull(mut p: Vec<Point>) -> Vec<Point> {
    if p.is_empty() {
        return vec![];
    }
    
    p.sort();
    let mut h = Vec::new();

    // lower hull
    for &pt in &p {
        while h.len() >= 2 && !ccw(h[h.len() - 2], h[h.len() - 1], pt) {
            h.pop();
        }
        h.push(pt);
    }

    // upper hull
    let t = h.len() + 1;
    for i in (0..p.len() - 1).rev() {
        let pt = p[i];
        while h.len() >= t && !ccw(h[h.len() - 2], h[h.len() - 1], pt) {
            h.pop();
        }
        h.push(pt);
    }

    h.pop();
    h
}

fn ccw(a: Point, b: Point, c: Point) -> bool {
    ((b.x - a.x) as i64 * (c.y - a.y) as i64) > ((b.y - a.y) as i64 * (c.x - a.x) as i64)
}

fn main() {
    let points = vec![
        Point { x: 16, y:  3 }, Point { x: 12, y: 17 }, Point { x:  0, y:  6 }, Point { x: -4, y: -6 }, Point { x: 16, y:  6 },
        Point { x: 16, y: -7 }, Point { x: 16, y: -3 }, Point { x: 17, y: -4 }, Point { x:  5, y: 19 }, Point { x: 19, y: -8 },
        Point { x:  3, y: 16 }, Point { x: 12, y: 13 }, Point { x:  3, y: -4 }, Point { x: 17, y:  5 }, Point { x: -3, y: 15 },
        Point { x: -3, y: -9 }, Point { x:  0, y: 11 }, Point { x: -9, y: -3 }, Point { x: -4, y: -2 }, Point { x: 12, y: 10 }
    ];
    
    let hull = convex_hull(points);
    
    // Pretty print exactly like the other languages
    let hull_str: Vec<String> = hull.iter().map(|p| p.to_string()).collect();
    println!("Convex Hull: [{}]", hull_str.join(", "));
}