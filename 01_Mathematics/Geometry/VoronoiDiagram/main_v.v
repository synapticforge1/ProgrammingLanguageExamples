// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (the Rosetta Code V solution draws its own anti-aliased image with floating-point distances and its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
import os

const w = 60
const h = 60
const n = 12

struct Rng {
	mut:
		state u64
}

fn (mut r Rng) next_value(limit int) int {
	r.state = r.state * 48271 % 2147483647
	return int(r.state % u64(limit))
}

fn main() {
	mut rng := Rng{
		state: 1
	}
	mut nx := []int{}
	mut ny := []int{}
	mut nr := []int{}
	mut ng := []int{}
	mut nb := []int{}
	for _ in 0 .. n {
		nx << rng.next_value(w)
		ny << rng.next_value(h)
		nr << rng.next_value(256)
		ng << rng.next_value(256)
		nb << rng.next_value(256)
	}
	mut out := 'P3\n${w} ${h}\n255\n'
	for y in 0 .. h {
		mut cells := []string{}
		for x in 0 .. w {
			mut dmin := (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y)
			mut j := 0
			for i in 1 .. n {
				d := (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y)
				if d < dmin {
					dmin = d
					j = i
				}
			}
			cells << '${nr[j]} ${ng[j]} ${nb[j]}'
		}
		out += cells.join(' ') + '\n'
	}
	os.write_file('voronoi.ppm', out) or { panic(err) }
	println('Wrote voronoi.ppm with ${n} sites')
}
