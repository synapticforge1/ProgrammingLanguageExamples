---
[dependencies]
---
// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D84): reads the plain-text PPM rsc/test_image.ppm (20x20, made for this collection; the path was the absolute /rsc/) instead of a JPEG and writes test_image_larger.ppm; the small RgbImage struct replaces the image crate, and the printed line gives the size and a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
use std::fs;

struct RgbImage {
    width: u32,
    height: u32,
    pixels: Vec<[u8; 3]>,
}

impl RgbImage {
    fn new(width: u32, height: u32) -> Self {
        RgbImage { width, height, pixels: vec![[0; 3]; (width * height) as usize] }
    }

    // A plain-text PPM: P3, width, height, 255, then r g b per pixel.
    fn open(path: &str) -> Result<Self, Box<dyn std::error::Error>> {
        let text = fs::read_to_string(path)?;
        let numbers = text.split_whitespace().skip(1).map(str::parse).collect::<Result<Vec<u32>, _>>()?;
        let pixels = numbers[3..].chunks(3).map(|c| [c[0] as u8, c[1] as u8, c[2] as u8]).collect();
        Ok(RgbImage { width: numbers[0], height: numbers[1], pixels })
    }

    fn save(&self, path: &str) -> std::io::Result<()> {
        let mut out = format!("P3\n{} {}\n255\n", self.width, self.height);
        for row in self.pixels.chunks(self.width as usize) {
            let row: Vec<String> = row.iter().map(|p| format!("{} {} {}", p[0], p[1], p[2])).collect();
            out.push_str(&row.join(" "));
            out.push('\n');
        }
        fs::write(path, out)
    }

    fn get_pixel(&self, x: u32, y: u32) -> [u8; 3] {
        self.pixels[(y * self.width + x) as usize]
    }

    fn put_pixel(&mut self, x: u32, y: u32, rgb: [u8; 3]) {
        self.pixels[(y * self.width + x) as usize] = rgb;
    }

    fn checksum(&self) -> u32 {
        self.pixels.iter().flatten().fold(0, |sum, &v| (sum * 31 + v as u32) % 1000003)
    }
}

fn lerp(s: f32, e: f32, t: f32) -> f32 {
    s + (e - s) * t
}

fn blerp(c00: f32, c10: f32, c01: f32, c11: f32, tx: f32, ty: f32) -> f32 {
    lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty)
}

fn scale(img: &RgbImage, scale_x: f32, scale_y: f32) -> RgbImage {
    let (width, height) = (img.width, img.height);
    let new_width = (width as f32 * scale_x) as u32;
    let new_height = (height as f32 * scale_y) as u32;

    let mut new_image = RgbImage::new(new_width, new_height);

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
            let c00 = img.get_pixel(gxi, gyi);
            let c10 = img.get_pixel(gxi_next, gyi);
            let c01 = img.get_pixel(gxi, gyi_next);
            let c11 = img.get_pixel(gxi_next, gyi_next);

            let mut rgb_values = [0u8; 3];
            for i in 0..3 {
                let b00 = c00[i] as f32;
                let b10 = c10[i] as f32;
                let b01 = c01[i] as f32;
                let b11 = c11[i] as f32;

                rgb_values[i] = blerp(b00, b10, b01, b11, tx, ty) as u8;
            }

            new_image.put_pixel(x, y, rgb_values);
        }
    }

    new_image
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Open the image
    let img = RgbImage::open("rsc/test_image.ppm")?;

    // Scale the image
    let scaled_img = scale(&img, 1.6, 1.6);

    // Save the result
    scaled_img.save("test_image_larger.ppm")?;
    println!("Wrote test_image_larger.ppm: {}x{}, checksum {}", scaled_img.width, scaled_img.height, scaled_img.checksum());

    Ok(())
}
