---
[dependencies]
ndarray = "0.15"
---
// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output line is "intersection at [0.0, -5.0, 5.0]" (no colon), to match main_py.py.

use ndarray::{array, Array1};

fn line_plane_collision(
    plane_normal: &Array1<f64>,
    plane_point: &Array1<f64>,
    ray_direction: &Array1<f64>,
    ray_point: &Array1<f64>,
    epsilon: f64,
) -> Result<Array1<f64>, String> {
    let ndotu = plane_normal.dot(ray_direction);

    if ndotu.abs() < epsilon {
        return Err("no intersection or line is within plane".to_string());
    }

    let w = ray_point - plane_point;
    let si = -plane_normal.dot(&w) / ndotu;
    let intersection = w + (si * ray_direction) + plane_point;

    Ok(intersection)
}

fn main() {
    let plane_normal = array![0.0, 0.0, 1.0];
    let plane_point = array![0.0, 0.0, 5.0];
    let ray_direction = array![0.0, -1.0, -1.0];
    let ray_point = array![0.0, 0.0, 10.0];

    if let Ok(psi) = line_plane_collision(&plane_normal, &plane_point, &ray_direction, &ray_point, 1e-6) {
        // .as_slice() ensures we print the values in the exact bracket format you requested
        println!("intersection at {:?}", psi.as_slice().unwrap());
    }
}
