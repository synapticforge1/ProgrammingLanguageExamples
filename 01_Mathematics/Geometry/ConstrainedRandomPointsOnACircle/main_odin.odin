// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
	px: [404]int
	py: [404]int
	n := 0
	for y in -15 ..= 15 {
		for x in -15 ..= 15 {
			r2 := x * x + y * y
			if r2 >= 100 && r2 <= 225 {
				px[n] = x
				py[n] = y
				n += 1
			}
		}
	}

	cells: [961]int
	state: u64 = 1
	for _ in 0 ..< 100 {
		state = state * 48271 % 2147483647
		k := int(state % u64(n))
		cells[(py[k] + 15) * 31 + (px[k] + 15)] = 1
	}

	b: strings.Builder
	strings.builder_init(&b)
	defer strings.builder_destroy(&b)
	strings.write_string(&b, "P3\n31 31\n255\n")
	count := 0
	for r in 0 ..< 31 {
		for c in 0 ..< 31 {
			if c > 0 {
				strings.write_string(&b, " ")
			}
			v := cells[r * 31 + c]
			strings.write_string(&b, v == 1 ? "255 0 255" : "0 0 0")
			count += v
		}
		strings.write_string(&b, "\n")
	}
	if os.write_entire_file("circle.ppm", transmute([]byte)strings.to_string(b)) != nil {
		os.exit(1)
	}
	fmt.printf("Wrote circle.ppm with %d distinct points\n", count)
}
