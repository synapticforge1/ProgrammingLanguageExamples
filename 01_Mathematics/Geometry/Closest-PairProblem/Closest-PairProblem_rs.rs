extern crate rand;
extern crate time;

use rand::Rng;
use std::collections::HashMap;
use std::f64;

const N: usize = 1_000_000;
const SCALE: f64 = 100.0;

#[derive(Clone)]
struct XY {
    x: f64,
    y: f64,
    key: i32,
}

impl XY {
    fn new(x: f64, y: f64, key: i32) -> Self {
        XY { x, y, key }
    }
}

fn d(p1: &XY, p2: &XY) -> f64 {
    ((p2.x - p1.x).powi(2) + (p2.y - p1.y).powi(2)).sqrt()
}

fn closest_pair(mut s: Vec<XY>) -> Result<(XY, XY), &'static str> {
    if s.len() < 2 {
        return Err("2 points required");
    }
    let mut dxi = 2.0 * SCALE;
    for i in 1..=s.len() {
        let rp = i % s.len();
        let xi = s[rp].clone();
        for (p, xn) in s.iter().enumerate() {
            if p != rp {
                let dq = d(&xi, xn);
                if dq < dxi {
                    dxi = dq;
                }
            }
        }
        let inv_b = 3.0 / dxi;
        let mx = (SCALE * inv_b) as i32 + 1;
        let mut hm: HashMap<i32, i32> = HashMap::new();
        for (ip, p) in s.iter_mut().enumerate() {
            let key = (p.x * inv_b) as i32 * mx + (p.y * inv_b) as i32;
            p.key = key;
            *hm.entry(key).or_insert(0) += 1;
        }
        let mut s2 = Vec::new();
        let nx = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1];
        for (i, p) in s.iter().enumerate() {
            let mut nn = 0;
            for &ofs in &nx {
                nn += *hm.get(&(p.key + ofs)).unwrap_or(&0);
                if nn > 1 {
                    s2.push(s[i].clone());
                    break;
                }
            }
        }
        if s2.is_empty() {
            break;
        }
        s = s2;
    }
    let inv_b = 1.0 / dxi;
    let mx = (SCALE * inv_b) as i32 + 1;
    let mut hm: HashMap<i32, Vec<usize>> = HashMap::new();
    for (i, p) in s.iter_mut().enumerate() {
        let key = (p.x * inv_b) as i32 * mx + (p.y * inv_b) as i32;
        p.key = key;
        hm.entry(key).or_insert_with(Vec::new).push(i);
    }
    let mut min_dist = SCALE * 2.0;
    let mut p1 = XY::new(0.0, 0.0, 0);
    let mut p2 = XY::new(0.0, 0.0, 0);
    let mut found = false;
    let nx = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1];
    for (ip, p) in s.iter().enumerate() {
        for &ofs in &nx {
            if let Some(indices) = hm.get(&(p.key + ofs)) {
                for &iq in indices {
                    if ip != iq {
                        let d1 = d(p, &s[iq]);
                        if d1 < min_dist {
                            min_dist = d1;
                            p1 = p.clone();
                            p2 = s[iq].clone();
                            found = true;
                        }
                    }
                }
            }
        }
    }
    if found {
        Ok((p1, p2))
    } else {
        Err("No closest pair found")
    }
}

fn main() {
    let mut rng = rand::thread_rng();
    let points: Vec<XY> = (0..N)
        .map(|_| XY::new(rng.gen::<f64>() * SCALE, rng.gen::<f64>() * SCALE, 0))
        .collect();
    match closest_pair(points) {
        Ok((p1, p2)) => {
            println!("{:?}, {:?}", p1, p2);
            println!("distance: {}", d(&p1, &p2));
        }
        Err(e) => println!("{}", e),
    }
}


