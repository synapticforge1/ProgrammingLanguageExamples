// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

centroid :: proc(pts: [][]f64) -> []f64 {
	n := len(pts)
	d := len(pts[0])
	ctr := make([]f64, d)
	for j in 0 ..< d {
		for i in 0 ..< n {
			ctr[j] += pts[i][j]
		}
		ctr[j] /= f64(n)
	}
	return ctr
}

// %v of an f64 is the shortest round-trip form; ".0" is added to a whole number, like Python's repr
fmt_f :: proc(sb: ^strings.Builder, x: f64) {
	s := fmt.tprintf("%v", x)
	strings.write_string(sb, s)
	if !strings.contains(s, ".") do strings.write_string(sb, ".0")
}

braces :: proc(sb: ^strings.Builder, v: []f64) {
	strings.write_string(sb, "{")
	for x, i in v {
		if i > 0 do strings.write_string(sb, ", ")
		fmt_f(sb, x)
	}
	strings.write_string(sb, "}")
}

main :: proc() {
	sets := [][][]f64{
		{{1.0}, {2.0}, {3.0}},
		{{8.0, 2.0}, {0.0, 0.0}},
		{{5.0, 5.0, 0.0}, {10.0, 10.0, 0.0}},
		{{1.0, 3.1, 6.5}, {-2.0, -5.0, 3.4}, {-7.0, -4.0, 9.0}, {2.0, 0.0, 3.0}},
		{{0.0, 0.0, 0.0, 0.0, 1.0}, {0.0, 0.0, 0.0, 1.0, 0.0}, {0.0, 0.0, 1.0, 0.0, 0.0}, {0.0, 1.0, 0.0, 0.0, 0.0}},
	}
	for pts in sets {
		sb := strings.builder_make()
		strings.write_string(&sb, "{")
		for p, i in pts {
			if i > 0 do strings.write_string(&sb, ", ")
			braces(&sb, p)
		}
		strings.write_string(&sb, "} => Centroid: ")
		braces(&sb, centroid(pts))
		fmt.println(strings.to_string(sb))
	}
}
