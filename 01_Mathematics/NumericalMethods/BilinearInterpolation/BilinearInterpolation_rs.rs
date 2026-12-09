extern crate image;

use image::{GenericImageView, ImageBuffer, Rgba};
use std::path::Path;

fn lerp(s: f32, e: f32, t: f32) -> f32 {
    s + (e - s) * t
}

fn blerp(c00: u8, c10: u8, c01: u8, c11: u8, tx: f32, ty: f32) -> u8 {
    lerp(lerp(c00 as f32, c10 as f32, tx), lerp(c01 as f32, c11 as f32, tx), ty) as u8
}

fn scale(img: &image::DynamicImage, scale_x: f32, scale_y: f32) -> ImageBuffer<Rgba<u8>, Vec<u8>> {
    let (width, height) = img.dimensions();
    let new_width = (width as f32 * scale_x) as u32;
    let new_height = (height as f32 * scale_y) as u32;
    let mut new_img = ImageBuffer::new(new_width, new_height);

    for x in 0..new_width {
        for y in 0..new_height {
            let gx = (x as f32) / new_width as f32 * (width - 1) as f32;
            let gy = (y as f32) / new_height as f32 * (height - 1) as f32;
            let gxi = gx as u32;
            let gyi = gy as u32;

            let c00 = img.get_pixel(gxi, gyi).0;
            let c10 = img.get_pixel(gxi + 1, gyi).0;
            let c01 = img.get_pixel(gxi, gyi + 1).0;
            let c11 = img.get_pixel(gxi + 1, gyi + 1).0;

            let red = blerp(c00[0], c10[0], c01[0], c11[0], gx - gxi as f32, gy - gyi as f32);
            let green = blerp(c00[1], c10[1], c01[1], c11[1], gx - gxi as f32, gy - gyi as f32);
            let blue = blerp(c00[2], c10[2], c01[2], c11[2], gx - gxi as f32, gy - gyi as f32);
            let alpha = blerp(c00[3], c10[3], c01[3], c11[3], gx - gxi as f32, gy - gyi as f32);

            new_img.put_pixel(x, y, Rgba([red, green, blue, alpha]));
        }
    }

    new_img
}

fn main() {
    let img = image::open(Path::new("Lenna100.jpg")).expect("Could not open the source file.");
    let scaled_img = scale(&img, 1.6, 1.6);
    scaled_img.save("Lenna100_larger.jpg").unwrap();
}