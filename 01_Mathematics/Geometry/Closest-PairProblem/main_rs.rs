---
[dependencies]
---
use std::collections::HashMap;

#[derive(Clone, Copy, Debug)]
struct XY {
    x: f64,
    y: f64,
    key: i64,
}

fn distance(p1: XY, p2: XY) -> f64 {
    ((p2.x - p1.x).powi(2) + (p2.y - p1.y).powi(2)).sqrt()
}

// Simple LCG-based pseudo-random number generator (std only)
struct LcgRng {
    state: u64,
}

impl LcgRng {
    fn new(seed: u64) -> Self {
        LcgRng { state: seed }
    }

    fn next(&mut self) -> u64 {
        // Constants from Numerical Recipes
        self.state = self.state.wrapping_mul(1664525).wrapping_add(1013904223);
        self.state
    }

    fn next_f64(&mut self) -> f64 {
        (self.next() >> 11) as f64 / (1u64 << 53) as f64
    }
}

fn closest_pair(mut s: Vec<XY>) -> Option<(XY, XY)> {
    if s.len() < 2 {
        return None;
    }

    let scale = 100.0;
    let mut dxi = 0.0;

    loop {
        let mut reduced = false;

        for j in 1..=s.len() {
            let rp = j % s.len();
            let xi = s[rp];
            dxi = 2.0 * scale;

            for (p_idx, &p) in s.iter().enumerate() {
                if p_idx != rp {
                    let dq = distance(xi, p);
                    if dq < dxi {
                        dxi = dq;
                    }
                }
            }

            let inv_b = 3.0 / dxi;
            let mx = ((scale * inv_b).floor() as i64).max(1) + 1;

            let mut hm: HashMap<i64, u32> = HashMap::new();
            for p in s.iter_mut() {
                let key = (p.x * inv_b).floor() as i64 * mx + (p.y * inv_b).floor() as i64;
                p.key = key;
                *hm.entry(key).or_insert(0) += 1;
            }

            let mut s2 = Vec::new();
            let nx = [
                -mx - 1,
                -mx,
                -mx + 1,
                -1,
                0,
                1,
                mx - 1,
                mx,
                mx + 1,
            ];

            for &p in &s {
                let mut nn = 0u32;
                for &ofs in &nx {
                    nn += hm.get(&(p.key + ofs)).copied().unwrap_or(0);
                    if nn > 1 {
                        s2.push(p);
                        break;
                    }
                }
            }

            if !s2.is_empty() {
                s = s2;
                reduced = true;
            }
        }

        if !reduced {
            break;
        }
    }

    if s.len() < 2 {
        return None;
    }

    let inv_b2 = 1.0 / dxi;
    let mx2 = ((scale * inv_b2).floor() as i64).max(1) + 1;

    let mut hm2: HashMap<i64, Vec<usize>> = HashMap::new();
    for (i, p) in s.iter_mut().enumerate() {
        let key = (p.x * inv_b2).floor() as i64 * mx2 + (p.y * inv_b2).floor() as i64;
        p.key = key;
        hm2.entry(key).or_insert_with(Vec::new).push(i);
    }

    let mut min_dist = scale * 2.0;
    let mut best_pair: Option<(XY, XY)> = None;

    let nx2 = [
        -mx2 - 1,
        -mx2,
        -mx2 + 1,
        -1,
        0,
        1,
        mx2 - 1,
        mx2,
        mx2 + 1,
    ];

    for (ip, &p) in s.iter().enumerate() {
        for &ofs in &nx2 {
            if let Some(indices) = hm2.get(&(p.key + ofs)) {
                for &iq in indices {
                    if ip != iq {
                        let d = distance(p, s[iq]);
                        if d < min_dist {
                            min_dist = d;
                            best_pair = Some((p, s[iq]));
                        }
                    }
                }
            }
        }
    }

    best_pair
}

fn main() {
    let scale = 100.0;
    let n = 1_000_000;

    let mut rng = LcgRng::new(12345); // fixed seed for reproducibility

    let mut points = Vec::with_capacity(n);
    for _ in 0..n {
        points.push(XY {
            x: rng.next_f64() * scale,
            y: rng.next_f64() * scale,
            key: 0,
        });
    }

    if let Some((p1, p2)) = closest_pair(points) {
        println!("Point 1: {{X: {:.6}, Y: {:.6}}}", p1.x, p1.y);
        println!("Point 2: {{X: {:.6}, Y: {:.6}}}", p2.x, p2.y);
        println!("Distance: {:.10}", distance(p1, p2));
    } else {
        println!("No pair found (should not happen with 1M points)");
    }
}