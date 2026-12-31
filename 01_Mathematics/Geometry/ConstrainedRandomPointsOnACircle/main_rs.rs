---
[dependencies]
---
// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D84): writes the 31x31 grid (one pixel per cell, magenta on black) as the plain-text PPM circle.ppm instead of a 600x600 PNG (no image crate).
// Changed (D29): the points come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404) instead of thread_rng.
use std::fs;

fn main() {
    // Collect all integer grid points inside the ring 10 <= r <= 15 (in integers: 100 <= x^2 + y^2 <= 225)
    let mut points: Vec<(i32, i32)> = Vec::new();
    for y in -15..=15 {
        for x in -15..=15 {
            let r2 = x * x + y * y;
            if r2 >= 100 && r2 <= 225 {
                points.push((x, y));
            }
        }
    }

    let mut grid = [[false; 31]; 31];
    let mut state: u64 = 1;
    for _ in 0..100 {
        state = state * 48271 % 2147483647;
        let (x, y) = points[(state % points.len() as u64) as usize];
        grid[(y + 15) as usize][(x + 15) as usize] = true;
    }

    let mut out = String::from("P3\n31 31\n255\n");
    let mut count = 0;
    for row in grid.iter() {
        let cells: Vec<&str> = row
            .iter()
            .map(|&v| {
                if v {
                    count += 1;
                    "255 0 255"
                } else {
                    "0 0 0"
                }
            })
            .collect();
        out.push_str(&cells.join(" "));
        out.push('\n');
    }
    fs::write("circle.ppm", out).expect("Failed to save PPM");
    println!("Wrote circle.ppm with {} distinct points", count);
}
