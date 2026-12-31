---
[dependencies]
---
// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: overlap prints True/False like main_py.py (the standard, D5), not true/false.
#[derive(Clone, Copy)]
struct Vector2 {
    x: f64,
    y: f64,
}

struct Projection {
    min: f64,
    max: f64,
}

fn dot(v1: Vector2, v2: Vector2) -> f64 {
    v1.x * v2.x + v1.y * v2.y
}

fn get_axes(poly: &[Vector2]) -> Vec<Vector2> {
    let mut axes = Vec::with_capacity(poly.len());
    for i in 0..poly.len() {
        let v1 = poly[i];
        let j = if i + 1 == poly.len() { 0 } else { i + 1 };
        let v2 = poly[j];
        let edge_x = v1.x - v2.x;
        let edge_y = v1.y - v2.y;
        axes.push(Vector2 { x: -edge_y, y: edge_x });
    }
    axes
}

fn project_onto_axis(poly: &[Vector2], axis: Vector2) -> Projection {
    let mut min = f64::MAX;
    let mut max = f64::MIN;
    for &v in poly {
        let p = dot(axis, v);
        if p < min { min = p; }
        if p > max { max = p; }
    }
    Projection { min, max }
}

fn projections_overlap(p1: &Projection, p2: &Projection) -> bool {
    !(p1.max < p2.min || p2.max < p1.min)
}

fn polygons_overlap(poly1: &[Vector2], poly2: &[Vector2]) -> bool {
    let axes1 = get_axes(poly1);
    let axes2 = get_axes(poly2);
    for axis in axes1.iter().chain(axes2.iter()) {
        let proj1 = project_onto_axis(poly1, *axis);
        let proj2 = project_onto_axis(poly2, *axis);
        if !projections_overlap(&proj1, &proj2) {
            return false;
        }
    }
    true
}

fn poly_to_string(poly: &[Vector2]) -> String {
    let parts: Vec<String> = poly
        .iter()
        .map(|p| format!("{{{}, {}}}", p.x, p.y))
        .collect();
    format!("{{{}}}", parts.join(", "))
}

fn main() {
    let poly1 = vec![
        Vector2 { x: 0.0, y: 0.0 }, Vector2 { x: 0.0, y: 2.0 },
        Vector2 { x: 1.0, y: 4.0 }, Vector2 { x: 2.0, y: 2.0 },
        Vector2 { x: 2.0, y: 0.0 }
    ];
    let poly2 = vec![
        Vector2 { x: 4.0, y: 0.0 }, Vector2 { x: 4.0, y: 2.0 },
        Vector2 { x: 5.0, y: 4.0 }, Vector2 { x: 6.0, y: 2.0 },
        Vector2 { x: 6.0, y: 0.0 }
    ];
    let poly3 = vec![
        Vector2 { x: 1.0, y: 0.0 }, Vector2 { x: 1.0, y: 2.0 },
        Vector2 { x: 5.0, y: 4.0 }, Vector2 { x: 9.0, y: 2.0 },
        Vector2 { x: 9.0, y: 0.0 }
    ];

    println!(
        "poly1 = {}, \npoly2 = {} \n=> poly1 and poly2 overlap? {}\n",
        poly_to_string(&poly1),
        poly_to_string(&poly2),
        if polygons_overlap(&poly1, &poly2) { "True" } else { "False" }
    );
    println!(
        "poly1 = {}, \npoly3 = {} \n=> poly1 and poly3 overlap? {}\n",
        poly_to_string(&poly1),
        poly_to_string(&poly3),
        if polygons_overlap(&poly1, &poly3) { "True" } else { "False" }
    );
    println!(
        "poly2 = {}, \npoly3 = {} \n=> poly2 and poly3 overlap? {}\n",
        poly_to_string(&poly2),
        poly_to_string(&poly3),
        if polygons_overlap(&poly2, &poly3) { "True" } else { "False" }
    );
}
