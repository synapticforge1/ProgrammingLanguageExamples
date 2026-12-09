---
[dependencies]
image = "0.25.9"
---
use image::{DynamicImage, GenericImageView, ImageBuffer, Rgb, RgbImage};
use std::path::Path;

fn lerp(s: f32, e: f32, t: f32) -> f32 {
    s + (e - s) * t
}

fn blerp(c00: f32, c10: f32, c01: f32, c11: f32, tx: f32, ty: f32) -> f32 {
    lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty)
}

fn scale(img: &DynamicImage, scale_x: f32, scale_y: f32) -> RgbImage {
    let (width, height) = img.dimensions();
    let new_width = (width as f32 * scale_x) as u32;
    let new_height = (height as f32 * scale_y) as u32;

    let mut new_image = ImageBuffer::new(new_width, new_height);
    let rgb_img = img.to_rgb8();

    for x in 0..new_width {
        for y in 0..new_height {
            // Calculate coordinates in the original image
            let gx = (x as f32 / new_width as f32) * (width - 1) as f32;
            let gy = (y as f32 / new_height as f32) * (height - 1) as f32;

            let gxi = gx as u32;
            let gyi = gy as u32;
            let gxi_next = (gxi + 1).min(width - 1);
            let gyi_next = (gyi + 1).min(height - 1);

            let tx = gx - gxi as f32;
            let ty = gy - gyi as f32;

            // Get the 4 surrounding pixels
            let c00 = rgb_img.get_pixel(gxi, gyi);
            let c10 = rgb_img.get_pixel(gxi_next, gyi);
            let c01 = rgb_img.get_pixel(gxi, gyi_next);
            let c11 = rgb_img.get_pixel(gxi_next, gyi_next);

            let mut rgb_values = [0u8; 3];
            for i in 0..3 {
                let b00 = c00[i] as f32;
                let b10 = c10[i] as f32;
                let b01 = c01[i] as f32;
                let b11 = c11[i] as f32;

                rgb_values[i] = blerp(b00, b10, b01, b11, tx, ty) as u8;
            }

            new_image.put_pixel(x, y, Rgb(rgb_values));
        }
    }

    new_image
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Open the image
    let img_path = Path::new("/rsc/Lenna100.jpg");
    let img = image::open(img_path)?;

    // Scale the image
    let scaled_img = scale(&img, 1.6, 1.6);

    // Save the result
    scaled_img.save("/rsc/Lenna100_larger_rs.jpg")?;
    println!("Image scaled and saved successfully.");

    Ok(())
}
