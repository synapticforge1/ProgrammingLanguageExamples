---
[dependencies]
---
// Original example from this collection (not a Rosetta Code task): Beam moment
// Existing Rust version from this collection (written before the 18-language conversion).
// Changed (D93): prints four beams with 6 decimals; it printed the first one in the language's default format.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
fn mom(w: f64, l: f64) -> f64 {
    w * l * l / 8.0
}

fn main() {
    for (w, l) in [(100.0, 10.0), (20.0, 6.0), (12.5, 4.0), (1.5, 0.5)] {
        println!("w = {:.6}, l = {:.6}: moment = {:.6}", w, l, mom(w, l));
    }
}
