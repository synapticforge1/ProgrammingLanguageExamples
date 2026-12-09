use image::{ImageBuffer, Rgb};
use rand::Rng;
use std::process::Command;

fn main() {
    let mut points = Vec::new();
    for y in -15..=15 {
        for x in -15..=15 {
            let c = ((x * x + y * y) as f64).sqrt();
            if 10.0 <= c && c <= 15.0 {
                points.push((x, y));
            }
        }
    }

    let mut img = ImageBuffer::<Rgb<u8>>::new(600, 600);
    let magenta = Rgb([255, 0, 255]);
    let mut rng = rand::thread_rng();

    for _ in 0..100 {
        let index = rng.gen_range(0..points.len());
        let (x, y) = points[index];
        let x = 290 + 19 * x;
        let y = 290 + 19 * y;
        for i in x..x+10 {
            for j in y..y+10 {
                img.put_pixel(i as u32, j as u32, magenta);
            }
        }
    }

    let filename = "Constrained_Random_Circle.png";
    img.save(filename).unwrap();
    Command::new("open").arg(filename).spawn().unwrap();
}