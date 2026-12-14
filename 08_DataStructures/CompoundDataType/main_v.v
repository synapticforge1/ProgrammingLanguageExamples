// Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct Point {
	x f64
	y f64
}

fn main() {
	p := Point{
		x: 1.0
		y: 2.5
	}
	println('x=${p.x:.1f}, y=${p.y:.1f}')
}
