// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:strconv"
import "core:strings"

Vec :: [2]f64

is_inside :: proc(a, b, c: Vec) -> bool {
	return (b.x - a.x) * (c.y - a.y) > (b.y - a.y) * (c.x - a.x)
}

get_intersection :: proc(a, b, p, q: Vec) -> Vec {
	a1, b1 := b.y - a.y, a.x - b.x
	c1 := a1 * a.x + b1 * a.y
	a2, b2 := q.y - p.y, p.x - q.x
	c2 := a2 * p.x + b2 * p.y
	d := a1 * b2 - a2 * b1
	return Vec{(b2 * c1 - b1 * c2) / d, (a1 * c2 - a2 * c1) / d}
}

clip_polygon :: proc(subject, clipper: []Vec) -> [dynamic]Vec {
	result := make([dynamic]Vec)
	for p in subject {
		append(&result, p)
	}
	len_clipper := len(clipper)
	for i in 0 ..< len_clipper {
		input_list := result
		result = make([dynamic]Vec)
		len_input := len(input_list)
		a := clipper[(i + len_clipper - 1) % len_clipper]
		b := clipper[i]
		for j in 0 ..< len_input {
			p := input_list[(j + len_input - 1) % len_input]
			q := input_list[j]
			if is_inside(a, b, q) {
				if !is_inside(a, b, p) {
					append(&result, get_intersection(a, b, p, q))
				}
				append(&result, q)
			} else if is_inside(a, b, p) {
				append(&result, get_intersection(a, b, p, q))
			}
		}
		delete(input_list)
	}
	return result
}

// each value rounded to 14 significant digits (D74): scientific text with 13 digits after the point, read back;
// %v prints the shortest form, and a whole number gets ".0"
fmt14 :: proc(x: f64) -> string {
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	s := fmt.tprintf("%v", v)
	if !strings.contains(s, ".") && !strings.contains(s, "e") {
		return fmt.tprintf("%s.0", s)
	}
	return s
}

// hundredths as an integer, so every language writes the same text: 116.67
svg_path :: proc(b: ^strings.Builder, pts: []Vec) {
	for p, i in pts {
		x := int(math.floor(p.x * 100 + 0.5))
		y := int(math.floor(p.y * 100 + 0.5))
		fmt.sbprintf(b, "%s %d.%02d %d.%02d ", i == 0 ? "M" : "L", x / 100, x % 100, y / 100, y % 100)
	}
	strings.write_string(b, "Z")
}

main :: proc() {
	subject := []Vec{{50, 150}, {200, 50}, {350, 150}, {350, 300}, {250, 300}, {200, 250}, {150, 350}, {100, 250}, {100, 200}}
	clipper := []Vec{{100, 100}, {300, 100}, {300, 300}, {100, 300}}
	result := clip_polygon(subject, clipper)

	fmt.println("Clipped polygon:")
	for p in result {
		fmt.printf("(%s, %s)\n", fmt14(p.x), fmt14(p.y))
	}

	b: strings.Builder
	strings.builder_init(&b)
	defer strings.builder_destroy(&b)
	strings.write_string(&b, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n")
	strings.write_string(&b, "<rect width=\"400\" height=\"400\" fill=\"white\"/>\n")
	strings.write_string(&b, "<path d=\"")
	svg_path(&b, subject)
	strings.write_string(&b, "\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n<path d=\"")
	svg_path(&b, clipper)
	strings.write_string(&b, "\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n<path d=\"")
	svg_path(&b, result[:])
	strings.write_string(&b, "\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n</svg>\n")
	if os.write_entire_file("plot.svg", transmute([]byte)strings.to_string(b)) != nil {
		os.exit(1)
	}
	fmt.println("Wrote plot.svg")
}
