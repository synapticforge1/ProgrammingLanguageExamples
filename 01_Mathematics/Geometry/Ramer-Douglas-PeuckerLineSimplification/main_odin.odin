// Rosetta Code: Ramer-Douglas-Peucker line simplification - https://rosettacode.org/wiki/Ramer-Douglas-Peucker_line_simplification
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strings"

Point :: struct {
	x, y: f64,
}

perpendicular_distance :: proc(p, a, b: Point) -> f64 {
	dx := b.x - a.x
	dy := b.y - a.y
	mag := math.sqrt(dx * dx + dy * dy)
	if mag > 0 {
		return abs((p.y - a.y) * dx - (p.x - a.x) * dy) / mag
	}
	return 0.0
}

// Returns the indices of the points kept between start and end.
simplify_dp :: proc(coords: []Point, start, end: int, tolerance: f64) -> [dynamic]int {
	max_distance := 0.0
	index := 0
	for i in start + 1 ..< end {
		d := perpendicular_distance(coords[i], coords[start], coords[end])
		if d > max_distance {
			max_distance = d
			index = i
		}
	}
	if max_distance > tolerance {
		results1 := simplify_dp(coords, start, index, tolerance)
		results2 := simplify_dp(coords, index, end, tolerance)
		defer delete(results2)
		// combine, removing the duplicate middle point
		pop(&results1)
		append(&results1, ..results2[:])
		return results1
	}
	result := make([dynamic]int)
	append(&result, start, end)
	return result
}

// Whole numbers print without ".0", like main_py.py's json.dumps.
fmt_num :: proc(v: f64) -> string {
	if v == math.floor(v) {
		return fmt.tprintf("%d", i64(v))
	}
	return fmt.tprintf("%v", v)
}

main :: proc() {
	coords := []Point{
		{0, 0}, {1, 0.1}, {2, -0.1}, {3, 5}, {4, 6},
		{5, 7}, {6, 8.1}, {7, 9}, {8, 9}, {9, 9},
	}
	kept := simplify_dp(coords, 0, len(coords) - 1, 1.0)
	defer delete(kept)

	sb := strings.builder_make()
	defer strings.builder_destroy(&sb)
	strings.write_string(&sb, "LineString [")
	for idx, n in kept {
		if n > 0 {
			strings.write_string(&sb, ", ")
		}
		fmt.sbprintf(&sb, "[%s, %s]", fmt_num(coords[idx].x), fmt_num(coords[idx].y))
	}
	strings.write_string(&sb, "]")
	fmt.println(strings.to_string(sb))
}
