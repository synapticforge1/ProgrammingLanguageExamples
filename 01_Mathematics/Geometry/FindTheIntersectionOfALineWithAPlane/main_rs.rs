---
[dependencies]
ndarray = "0.15"
---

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
        println!("intersection at: {:?}", psi.as_slice().unwrap());
    }
}