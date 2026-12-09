use std::f64;

#[derive(Clone, Copy)]
struct Vector2 {
    x: f64,
    y: f64,
}

#[derive(Clone, Copy)]
struct Projection {
    min: f64,
    max: f64,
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
    for &vector in &poly[1..] {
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

fn polygons_overlap(poly1: &[[f64; 2]], poly2: &[[f64; 2]]) -> bool {
    let mut axes1 = vec![Vector2 { x: 0.0, y: 0.0 }; poly1.len()];
    let mut axes2 = vec![Vector2 { x: 0.0, y: 0.0 }; poly2.len()];
    get_axes(poly1, &mut axes1);
    get_axes(poly2, &mut axes2);
    for &axis in &axes1 {
        let proj1 = project_onto_axis(poly1, axis);
        let proj2 = project_onto_axis(poly2, axis);
        if !projections_overlap(proj1, proj2) {
            return false;
        }
    }
    for &axis in &axes2 {
        let proj1 = project_onto_axis(poly1, axis);
        let proj2 = project_onto_axis(poly2, axis);
        if !projections_overlap(proj1, proj2) {
            return false;
        }
    }
    true
}

fn print_poly(poly: &[[f64; 2]]) {
    print!("{{ ");
    for (i, vertex) in poly.iter().enumerate() {
        print!("{{{}, {}}}", vertex[0], vertex[1]);
        if i < poly.len() - 1 {
            print!(", ");
        }
    }
    println!(" }}");
}

fn main() {
    let poly1 = [[0.0, 0.0], [0.0, 2.0], [1.0, 4.0], [2.0, 2.0], [2.0, 0.0]];
    let poly2 = [[4.0, 0.0], [4.0, 2.0], [5.0, 4.0], [6.0, 2.0], [6.0, 0.0]];
    let poly3 = [[1.0, 0.0], [1.0, 2.0], [5.0, 4.0], [9.0, 2.0], [9.0, 0.0]];
    println!("poly1 = ");
    print_poly(&poly1);
    println!("poly2 = ");
    print_poly(&poly2);
    println!("poly3 = ");
    print_poly(&poly3);
    println!();
    println!(
        "poly1 and poly2 overlap? {}",
        polygons_overlap(&poly1, &poly2)
    );
    println!(
        "poly1 and poly3 overlap? {}",
        polygons_overlap(&poly1, &poly3)
    );
    println!(
        "poly2 and poly3 overlap? {}",
        polygons_overlap(&poly2, &poly3)
    );
}