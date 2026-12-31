// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D29, D84): random values come from the shared minstd generator (state starts at 1) instead of the rand crates; writes the plain-text PPM files origin.ppm and clusters.ppm (colour values 0 to 9) instead of PNG files, so it needs no crates, and prints size and checksum of each.
// Changed: a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of an f64; pixels are rounded down (they were cut towards zero); prints the table of cluster centroids that main_py.py prints.
use std::fs;

struct Minstd {
    state: i64,
}

impl Minstd {
    fn next(&mut self) -> i64 {
        self.state = self.state * 48271 % 2147483647;
        self.state
    }

    fn float(&mut self) -> f64 {
        self.next() as f64 / 2147483647.0
    }

    fn below(&mut self, n: usize) -> usize {
        self.next() as usize % n
    }

    fn normal(&mut self, mean: f64, stdv: f64) -> f64 {
        let total: i64 = (0..12).map(|_| self.next()).sum();
        mean + stdv * (total as f64 / 2147483647.0 - 6.0)
    }
}

fn to_grid(v: f64) -> f64 {
    (v * 16.0 + 0.5).floor() / 16.0
}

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

fn kmpp(k: usize, data: &mut [R2C], rng: &mut Minstd) {
    // 1. Seed Selection (K-Means++)
    let mut seeds = Vec::with_capacity(k);
    let first = data[rng.below(data.len())];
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

        let target = rng.float() * sum_d2;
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
    loop {
        let (new_means, _) = centroids(k, data);

        let mut changes = 0;
        for p in data.iter_mut() {
            let (c_min, _) = nearest(p.x, p.y, &new_means);
            if c_min != p.c {
                changes += 1;
                p.c = c_min;
            }
        }

        if changes == 0 {
            break;
        }
    }
}

// The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0.
fn centroids(k: usize, data: &[R2C]) -> (Vec<R2>, Vec<usize>) {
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
    (new_means, m_len)
}

fn vis(ec: &ECParam, data: &[R2C], filename: &str, rng: &mut Minstd) {
    let width = (ec.x_box + 2.0 * ec.stdv) as usize;
    let height = (ec.y_box + 2.0 * ec.stdv) as usize;

    let colors: Vec<[usize; 3]> = (0..ec.k)
        .map(|_| [rng.below(10), rng.below(10), rng.below(10)])
        .collect();

    let mut img = vec![[9; 3]; width * height];

    for p in data {
        let imx = (p.x + ec.stdv).floor() as i32;
        let imy = (ec.y_box + ec.stdv - p.y).floor() as i32;
        if imx >= 0 && imx < width as i32 && imy >= 0 && imy < height as i32 {
            img[imy as usize * width + imx as usize] = colors[p.c];
        }
    }

    let mut text = format!("P3\n{width} {height}\n9\n");
    for row in img.chunks(width) {
        let values: Vec<String> = row.iter().flatten().map(|v| v.to_string()).collect();
        text += &(values.join(" ") + "\n");
    }
    fs::write(filename, text).expect("Failed to save image");
    let checksum = img.iter().flatten().fold(0, |total, v| (total * 31 + v) % 1000003);
    println!("Wrote {filename}: {width}x{height}, checksum {checksum}");
}

fn main() {
    let ec = ECParam { k: 6, n_points: 30000, x_box: 300.0, y_box: 200.0, stdv: 30.0 };
    let mut rng = Minstd { state: 1 };
    let mut data = Vec::with_capacity(ec.n_points);
    let mut origins = Vec::with_capacity(ec.k);

    for i in 0..ec.k {
        let ox = rng.float() * ec.x_box;
        let oy = rng.float() * ec.y_box;
        origins.push(R2 { x: ox, y: oy });

        for _ in 0..(ec.n_points / ec.k) {
            data.push(R2C {
                x: to_grid(rng.normal(ox, ec.stdv)),
                y: to_grid(rng.normal(oy, ec.stdv)),
                c: i,
            });
        }
    }

    vis(&ec, &data, "origin.ppm", &mut rng);
    
    println!("\nData set origins:");
    println!("    x      y");
    for o in &origins {
        println!("{:5.1}  {:5.1}", o.x, o.y);
    }

    kmpp(ec.k, &mut data, &mut rng);

    println!("\nCluster centroids, mean distance from centroid, number of points:");
    println!("    x      y  distance  points");
    let (cent, c_len) = centroids(ec.k, &data);
    let mut dist = vec![0.0; ec.k];
    for p in &data {
        dist[p.c] += nearest(p.x, p.y, &cent[p.c..=p.c]).1;
    }
    for i in 0..ec.k {
        let mean = if c_len[i] > 0 { dist[i] / c_len[i] as f64 } else { 0.0 };
        println!("{:5.1}  {:5.1}  {:8.1}  {:6}", cent[i].x, cent[i].y, mean, c_len[i]);
    }
    println!();
    vis(&ec, &data, "clusters.ppm", &mut rng);
}
