---
[dependencies]
image = "0.25"
rand = "0.8"
---

use image::{ImageBuffer, Rgb, RgbImage};
use rand::prelude::*;
use std::path::Path;

fn main() {
    // Collect all integer grid points inside the ring 10 ≤ r ≤ 15
    let mut points = Vec::new();
    for y in -15..=15 {
        for x in -15..=15 {
            let r = ((x * x + y * y) as f64).sqrt();
            if r >= 10.0 && r <= 15.0 {
                points.push((x, y));
            }
        }
    }

    const WIDTH: u32 = 600;
    const HEIGHT: u32 = 600;

    // Create image buffer with white background
    let mut img: RgbImage = ImageBuffer::new(WIDTH, HEIGHT);
    for pixel in img.pixels_mut() {
        *pixel = Rgb([0, 0, 0]);
    }

    // Randomly place 100 magenta dots
    let mut rng = thread_rng();
    for _ in 0..100 {
        let (x, y) = points.choose(&mut rng).copied().unwrap();
        let cx = 290 + 19 * x + 5;
        let cy = 290 + 19 * y + 5;

        // Filled circle of radius 5
        for dy in -5..=5 {
            for dx in -5..=5 {
                if dx * dx + dy * dy <= 25 {
                    let px = cx + dx;
                    let py = cy + dy;
                    if px < WIDTH as i32 && py < HEIGHT as i32 {
                        img.put_pixel(px as u32, py as u32, Rgb([255, 0, 255]));
                    }
                }
            }
        }
    }

    // Save as PNG
    let path = Path::new("/rsc/Constrained_Random_Circle_rs.png");
    img.save(path).expect("Failed to save PNG");
    println!("PNG created successfully → {}", path.display());
}