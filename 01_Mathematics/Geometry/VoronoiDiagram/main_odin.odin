// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
package main

import "core:fmt"
import "core:os"
import "core:strings"

W :: 60
H :: 60
N :: 12

state: u64 = 1

next_value :: proc(limit: int) -> int {
	state = state * 48271 % 2147483647
	return int(state % u64(limit))
}

main :: proc() {
	nx, ny, nr, ng, nb: [N]int
	for i in 0 ..< N {
		nx[i] = next_value(W)
		ny[i] = next_value(H)
		nr[i] = next_value(256)
		ng[i] = next_value(256)
		nb[i] = next_value(256)
	}

	b: strings.Builder
	strings.builder_init(&b)
	defer strings.builder_destroy(&b)
	fmt.sbprintf(&b, "P3\n%d %d\n255\n", W, H)
	for y in 0 ..< H {
		for x in 0 ..< W {
			dmin := (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y)
			j := 0
			for i in 1 ..< N {
				d := (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y)
				if d < dmin {
					dmin = d
					j = i
				}
			}
			if x > 0 {
				strings.write_string(&b, " ")
			}
			fmt.sbprintf(&b, "%d %d %d", nr[j], ng[j], nb[j])
		}
		strings.write_string(&b, "\n")
	}
	if os.write_entire_file("voronoi.ppm", transmute([]byte)strings.to_string(b)) != nil {
		os.exit(1)
	}
	fmt.printf("Wrote voronoi.ppm with %d sites\n", N)
}
