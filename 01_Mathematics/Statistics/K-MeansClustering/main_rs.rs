---
[dependencies]
rand = "0.8"
rand_distr = "0.4"
image = "0.24"
---

use image::{Rgb, RgbImage};
use rand::prelude::*;
use rand_distr::{Distribution, Normal};
use std::env;
use std::path::PathBuf;

#[derive(Clone, Copy, Debug)]
struct R2 {
    x: f64,
    y: f64,
}

#[derive(Clone, Copy, Debug)]
struct R2C {
    x: f64,
    y: f64,
    c: usize,
}

struct ECParam {
    k: usize,
    n_points: usize,
    x_box: f64,
    y_box: f64,
    stdv: f64,
}

fn nearest(p_x: f64, p_y: f64, means: &[R2]) -> (usize, f64) {
    let mut i_min = 0;
    let mut d_min = ((p_x - means[0].x).powi(2) + (p_y - means[0].y).powi(2)).sqrt();

    for (i, mean) in means.iter().enumerate().skip(1) {
        let d = ((p_x - mean.x).powi(2) + (p_y - mean.y).powi(2)).sqrt();
        if d < d_min {
            d_min = d;
            i_min = i;
        }
    }
    (i_min, d_min)
}

fn kmpp(k: usize, data: &mut [R2C]) {
    let mut rng = thread_rng();
    
    // 1. Seed Selection (K-Means++)
    let mut seeds = Vec::with_capacity(k);
    let first = data[rng.gen_range(0..data.len())];
    seeds.push(R2 { x: first.x, y: first.y });

    for _ in 1..k {
        let mut d2 = Vec::with_capacity(data.len());
        let mut sum_d2 = 0.0;
        for p in data.iter() {
            let (_, d_min) = nearest(p.x, p.y, &seeds);
            let dist_sq = d_min * d_min;
            d2.push(dist_sq);
            sum_d2 += dist_sq;
        }

        let target = rng.gen::<f64>() * sum_d2;
        let mut current_sum = 0.0;
        let mut selected_idx = 0;
        for (idx, &dist_sq) in d2.iter().enumerate() {
            current_sum += dist_sq;
            if current_sum >= target {
                selected_idx = idx;
                break;
            }
        }
        seeds.push(R2 { x: data[selected_idx].x, y: data[selected_idx].y });
    }

    // 2. Initial assignment
    for p in data.iter_mut() {
        p.c = nearest(p.x, p.y, &seeds).0;
    }

    // 3. Refinement Loop
    #[allow(unused_assignments)] // This suppresses the warning for this block
    loop {
        let mut new_means = vec![R2 { x: 0.0, y: 0.0 }; k];
        let mut m_len = vec![0; k];

        for p in data.iter() {
            new_means[p.c].x += p.x;
            new_means[p.c].y += p.y;
            m_len[p.c] += 1;
        }

        for i in 0..k {
            if m_len[i] > 0 {
                new_means[i].x /= m_len[i] as f64;
                new_means[i].y /= m_len[i] as f64;
            }
        }

        let mut changes = 0;
        for p in data.iter_mut() {
            let (c_min, _) = nearest(p.x, p.y, &new_means);
            if c_min != p.c {
                changes += 1;
                p.c = c_min;
            }
        }

        // Logic fix: Only update seeds if we are going to iterate again
        if changes == 0 {
            break;
        }

        seeds = new_means;
    }
}

fn vis(ec: &ECParam, data: &[R2C], filename: &str) {
    let width = (ec.x_box + 2.0 * ec.stdv) as u32;
    let height = (ec.y_box + 2.0 * ec.stdv) as u32;
    let mut img = RgbImage::new(width, height);
    let mut rng = thread_rng();

    let colors: Vec<Rgb<u8>> = (0..ec.k)
        .map(|_| Rgb([rng.gen(), rng.gen(), rng.gen()]))
        .collect();

    for pixel in img.pixels_mut() { *pixel = Rgb([255, 255, 255]); }

    for p in data {
        let imx = (p.x + ec.stdv) as i32;
        let imy = (ec.y_box + ec.stdv - p.y) as i32;
        if imx >= 0 && imx < width as i32 && imy >= 0 && imy < height as i32 {
            img.put_pixel(imx as u32, imy as u32, colors[p.c]);
        }
    }

    let mut path = env::current_dir().unwrap_or_else(|_| PathBuf::from("."));
    path.push(format!("{}.png", filename));
    img.save(&path).expect("Failed to save image");
    println!("Saved: {:?}", path);
}

fn main() {
    let ec = ECParam { k: 6, n_points: 30000, x_box: 300.0, y_box: 200.0, stdv: 30.0 };
    let mut rng = thread_rng();
    let mut data = Vec::with_capacity(ec.n_points);
    let mut origins = Vec::with_capacity(ec.k);

    for i in 0..ec.k {
        let ox = rng.gen::<f64>() * ec.x_box;
        let oy = rng.gen::<f64>() * ec.y_box;
        origins.push(R2 { x: ox, y: oy });

        let normal_x = Normal::new(ox, ec.stdv).unwrap();
        let normal_y = Normal::new(oy, ec.stdv).unwrap();

        for _ in 0..(ec.n_points / ec.k) {
            data.push(R2C {
                x: normal_x.sample(&mut rng),
                y: normal_y.sample(&mut rng),
                c: i,
            });
        }
    }

    vis(&ec, &data, "/rsc/origin_rs");
    
    println!("Data set origins:");
    println!("    x      y");
    for o in &origins {
        println!("{:5.1}  {:5.1}", o.x, o.y);
    }

    kmpp(ec.k, &mut data);

    println!("\nClustering complete.");
    vis(&ec, &data, "/rsc/clusters_rs");
}