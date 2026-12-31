// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn centroid(pts [][]f64) []f64 {
	n := pts.len
	d := pts[0].len
	mut ctr := []f64{len: d}
	for j in 0 .. d {
		for i in 0 .. n {
			ctr[j] += pts[i][j]
		}
		ctr[j] /= f64(n)
	}
	return ctr
}

// V's f64.str() is the shortest round-trip form with ".0" on a whole number, like Python's repr
fn braces(v []f64) string {
	return '{' + v.map(it.str()).join(', ') + '}'
}

fn main() {
	sets := [
		[[1.0], [2.0], [3.0]],
		[[8.0, 2.0], [0.0, 0.0]],
		[[5.0, 5.0, 0.0], [10.0, 10.0, 0.0]],
		[[1.0, 3.1, 6.5], [-2.0, -5.0, 3.4], [-7.0, -4.0, 9.0], [2.0, 0.0, 3.0]],
		[[0.0, 0.0, 0.0, 0.0, 1.0], [0.0, 0.0, 0.0, 1.0, 0.0], [0.0, 0.0, 1.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0, 0.0]],
	]
	for pts in sets {
		println('{' + pts.map(braces(it)).join(', ') + '} => Centroid: ' + braces(centroid(pts)))
	}
}
