use std::f64;

#[derive(Debug, Copy, Clone)]
struct Vector2 {
    x: f64,
    y: f64,
}

#[derive(Debug, Copy, Clone)]
struct Projection {
    min: f64,
    max: f64,
}

#[derive(Debug, Copy, Clone)]
struct Rectangle {
    x: f64,
    y: f64,
    w: f64,
    h: f64,
}

fn dot(v1: Vector2, v2: Vector2) -> f64 {
    v1.x * v2.x + v1.y * v2.y
}

fn get_axes(poly: &[[f64; 2]], axes: &mut [Vector2]) {
    for (i, axis) in axes.iter_mut().enumerate() {
        let vector1 = Vector2 {
            x: poly[i][0],
            y: poly[i][1],
        };
        let j = if i + 1 == poly.len() { 0 } else { i + 1 };
        let vector2 = Vector2 {
            x: poly[j][0],
            y: poly[j][1],
        };
        let edge = Vector2 {
            x: vector1.x - vector2.x,
            y: vector1.y - vector2.y,
        };
        axis.x = -edge.y;
        axis.y = edge.x;
    }
}

fn project_onto_axis(poly: &[[f64; 2]], axis: Vector2) -> Projection {
    let vector0 = Vector2 {
        x: poly[0][0],
        y: poly[0][1],
    };
    let mut min = dot(axis, vector0);
    let mut max = min;
    for vector in &poly[1..] {
        let p = dot(axis, Vector2 { x: vector[0], y: vector[1] });
        if p < min {
            min = p;
        } else if p > max {
            max = p;
        }
    }
    Projection { min, max }
}

fn projections_overlap(proj1: Projection, proj2: Projection) -> bool {
    !(proj1.max < proj2.min || proj2.max < proj1.min)
}

fn rect_to_polygon(rect: Rectangle, poly: &mut [[f64; 2]]) {
    poly[0] = [rect.x, rect.y];
    poly[1] = [rect.x, rect.y + rect.h];
    poly[2] = [rect.x + rect.w, rect.y + rect.h];
    poly[3] = [rect.x + rect.w, rect.y];
}

fn polygon_overlaps_rect(poly1: &[[f64; 2]], rect: Rectangle) -> bool {
    let len2 = 4;
    let mut axes1 = vec![Vector2 { x: 0.0, y: 0.0 }; poly1.len()];
    let mut axes2 = vec![Vector2 { x: 0.0, y: 0.0 }; len2];
    let mut poly2 = [[0.0; 2]; 4];
    rect_to_polygon(rect, &mut poly2);
    get_axes(poly1, &mut axes1);
    get_axes(&poly2, &mut axes2);
    for axis in axes1.iter().chain(axes2.iter()) {
        let proj1 = project_onto_axis(poly1, *axis);
        let proj2 = project_onto_axis(&poly2, *axis);
        if !projections_overlap(proj1, proj2) {
            return false;
        }
    }
    true
}

fn print_poly(poly: &[[f64; 2]]) {
    println!("{:?}", poly);
}

fn main() {
    let poly: [[f64; 2]; 5] = [[0.0, 0.0], [0.0, 2.0], [1.0, 4.0], [2.0, 2.0], [2.0, 0.0]];
    let rect1 = Rectangle { x: 4.0, y: 0.0, w: 2.0, h: 2.0 };
    let rect2 = Rectangle { x: 1.0, y: 0.0, w: 8.0, h: 2.0 };
    println!("poly  = ");
    print_poly(&poly);
    println!("rect1 = {:?} => ", rect1);
    let mut poly2 = [[0.0; 2]; 4];
    rect_to_polygon(rect1, &mut poly2);
    print_poly(&poly2);
    println!("rect2 = {:?} => ", rect2);
    rect_to_polygon(rect2, &mut poly2);
    print_poly(&poly2);
    println!();
    println!("poly and rect1 overlap? {}", polygon_overlaps_rect(&poly, rect1));
    println!("poly and rect2 overlap? {}", polygon_overlaps_rect(&poly, rect2));
}