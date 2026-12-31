---
[dependencies]
---
// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (the Rosetta Code Rust solution draws its own anti-aliased image with floating-point distances and its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
use std::fs;

const W: i32 = 60;
const H: i32 = 60;
const N: usize = 12;

fn next_value(state: &mut u64, limit: i32) -> i32 {
    *state = *state * 48271 % 2147483647;
    (*state % limit as u64) as i32
}

fn main() {
    let mut state: u64 = 1;
    let (mut nx, mut ny, mut nr, mut ng, mut nb) = (vec![], vec![], vec![], vec![], vec![]);
    for _ in 0..N {
        nx.push(next_value(&mut state, W));
        ny.push(next_value(&mut state, H));
        nr.push(next_value(&mut state, 256));
        ng.push(next_value(&mut state, 256));
        nb.push(next_value(&mut state, 256));
    }
    let mut out = format!("P3\n{} {}\n255\n", W, H);
    for y in 0..H {
        let mut row: Vec<String> = Vec::new();
        for x in 0..W {
            let mut dmin = (nx[0] - x).pow(2) + (ny[0] - y).pow(2);
            let mut j = 0;
            for i in 1..N {
                let d = (nx[i] - x).pow(2) + (ny[i] - y).pow(2);
                if d < dmin {
                    dmin = d;
                    j = i;
                }
            }
            row.push(format!("{} {} {}", nr[j], ng[j], nb[j]));
        }
        out.push_str(&row.join(" "));
        out.push('\n');
    }
    fs::write("voronoi.ppm", out).expect("Failed to save PPM");
    println!("Wrote voronoi.ppm with {} sites", N);
}
