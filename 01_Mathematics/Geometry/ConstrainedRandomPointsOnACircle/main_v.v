// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (the Rosetta Code V solution draws to a window or uses its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
import os

fn main() {
	mut px := []int{}
	mut py := []int{}
	for y in -15 .. 16 {
		for x in -15 .. 16 {
			r2 := x * x + y * y
			if r2 >= 100 && r2 <= 225 {
				px << x
				py << y
			}
		}
	}

	mut grid := [][]int{len: 31, init: []int{len: 31}}
	mut state := u64(1)
	for _ in 0 .. 100 {
		state = state * 48271 % 2147483647
		k := int(state % u64(px.len))
		grid[py[k] + 15][px[k] + 15] = 1
	}

	mut out := 'P3\n31 31\n255\n'
	mut count := 0
	for row in grid {
		mut cells := []string{}
		for v in row {
			cells << if v == 1 { '255 0 255' } else { '0 0 0' }
			count += v
		}
		out += cells.join(' ') + '\n'
	}
	os.write_file('circle.ppm', out) or { panic(err) }
	println('Wrote circle.ppm with ${count} distinct points')
}
