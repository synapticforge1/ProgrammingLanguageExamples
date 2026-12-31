---
[dependencies]
---
// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): a comma after each polygon and the Python words True and False.
#[derive(Clone, Copy, Debug)]
struct Vector2 {
    x: f64,
    y: f64,
}

#[derive(Clone, Copy)]
struct Projection {
    min: f64,
    max: f64,
}

struct Rectangle {
    x: f64,
    y: f64,
    w: f64,
    h: f64,
}

fn dot(a: Vector2, b: Vector2) -> f64 {
    a.x * b.x + a.y * b.y
}

fn get_axes(poly: &[Vector2]) -> Vec<Vector2> {
    let mut axes = Vec::with_capacity(poly.len());
    for i in 0..poly.len() {
        let v1 = poly[i];
        let v2 = poly[(i + 1) % poly.len()];
        let edge = Vector2 { x: v1.x - v2.x, y: v1.y - v2.y };
        axes.push(Vector2 { x: -edge.y, y: edge.x });
    }
    axes
}

fn project(poly: &[Vector2], axis: Vector2) -> Projection {
    let mut min = dot(axis, poly[0]);
    let mut max = min;
    for i in 1..poly.len() {
        let p = dot(axis, poly[i]);
        if p < min { min = p; }
        else if p > max { max = p; }
    }
    Projection { min, max }
}

fn projections_overlap(a: Projection, b: Projection) -> bool {
    !(a.max < b.min || b.max < a.min)
}

fn rect_to_polygon(r: &Rectangle) -> Vec<Vector2> {
    vec![
        Vector2 { x: r.x, y: r.y },
        Vector2 { x: r.x, y: r.y + r.h },
        Vector2 { x: r.x + r.w, y: r.y + r.h },
        Vector2 { x: r.x + r.w, y: r.y },
    ]
}

fn polygon_overlaps_rect(poly1: &[Vector2], rect: &Rectangle) -> bool {
    let poly2 = rect_to_polygon(rect);
    let axes1 = get_axes(poly1);
    let axes2 = get_axes(&poly2);

    for &axis in &axes1 {
        if !projections_overlap(project(poly1, axis), project(&poly2, axis)) {
            return false;
        }
    }
    for &axis in &axes2 {
        if !projections_overlap(project(poly1, axis), project(&poly2, axis)) {
            return false;
        }
    }
    true
}

fn poly_str(poly: &[Vector2]) -> String {
    let parts: Vec<String> = poly.iter()
        .map(|v| format!("{{{}, {}}}", v.x, v.y))
        .collect();
    format!("{{ {} }}", parts.join(", "))
}

fn py_bool(b: bool) -> &'static str {
    if b { "True" } else { "False" }
}

fn main() {
    let poly = vec![
        Vector2 { x: 0.0, y: 0.0 },
        Vector2 { x: 0.0, y: 2.0 },
        Vector2 { x: 1.0, y: 4.0 },
        Vector2 { x: 2.0, y: 2.0 },
        Vector2 { x: 2.0, y: 0.0 },
    ];

    let rect1 = Rectangle { x: 4.0, y: 0.0, w: 2.0, h: 2.0 };
    let rect2 = Rectangle { x: 1.0, y: 0.0, w: 8.0, h: 2.0 };

    let poly_rect1 = rect_to_polygon(&rect1);
    let poly_rect2 = rect_to_polygon(&rect2);

    println!("poly = {},   rect1 = {}   =>   poly and rect1 overlap? {}",
             poly_str(&poly), poly_str(&poly_rect1), py_bool(polygon_overlaps_rect(&poly, &rect1)));

    println!("poly = {},   rect2 = {}   =>   poly and rect2 overlap? {}",
             poly_str(&poly), poly_str(&poly_rect2), py_bool(polygon_overlaps_rect(&poly, &rect2)));
}
