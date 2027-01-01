// Original example from this collection (not a Rosetta Code task): Beam moment
// Transliterated from main_py.py.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
fn mom(w f64, l f64) f64 {
	return w * l * l / 8
}

fn main() {
	for beam in [[100.0, 10.0], [20.0, 6.0], [12.5, 4.0], [1.5, 0.5]] {
		w, l := beam[0], beam[1]
		println('w = ${w:.6f}, l = ${l:.6f}: moment = ${mom(w, l):.6f}')
	}
}
