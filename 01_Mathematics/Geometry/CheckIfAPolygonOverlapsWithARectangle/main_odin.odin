// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

Vector2 :: struct {
	x, y: f64,
}

Projection :: struct {
	min, max: f64,
}

Rectangle :: struct {
	x, y, w, h: f64,
}

dot :: proc(v1, v2: Vector2) -> f64 {
	return v1.x * v2.x + v1.y * v2.y
}

get_axes :: proc(poly: [][2]f64) -> []Vector2 {
	axes := make([]Vector2, len(poly))
	for i in 0 ..< len(poly) {
		vector1 := Vector2{poly[i][0], poly[i][1]}
		j := 0 if i + 1 == len(poly) else i + 1
		vector2 := Vector2{poly[j][0], poly[j][1]}
		edge := Vector2{vector1.x - vector2.x, vector1.y - vector2.y}
		axes[i] = Vector2{-edge.y, edge.x}
	}
	return axes
}

project_onto_axis :: proc(poly: [][2]f64, axis: Vector2) -> Projection {
	min_val := dot(axis, Vector2{poly[0][0], poly[0][1]})
	max_val := min_val
	for i in 1 ..< len(poly) {
		p := dot(axis, Vector2{poly[i][0], poly[i][1]})
		if p < min_val {
			min_val = p
		} else if p > max_val {
			max_val = p
		}
	}
	return Projection{min_val, max_val}
}

projections_overlap :: proc(p1, p2: Projection) -> bool {
	return !(p1.max < p2.min || p2.max < p1.min)
}

rect_to_polygon :: proc(r: Rectangle) -> [4][2]f64 {
	return {{r.x, r.y}, {r.x, r.y + r.h}, {r.x + r.w, r.y + r.h}, {r.x + r.w, r.y}}
}

polygon_overlaps_rect :: proc(poly1: [][2]f64, rect: Rectangle) -> bool {
	poly2 := rect_to_polygon(rect)
	axes1 := get_axes(poly1)
	axes2 := get_axes(poly2[:])
	defer delete(axes1)
	defer delete(axes2)
	for axis in axes1 {
		if !projections_overlap(project_onto_axis(poly1, axis), project_onto_axis(poly2[:], axis)) {
			return false
		}
	}
	for axis in axes2 {
		if !projections_overlap(project_onto_axis(poly1, axis), project_onto_axis(poly2[:], axis)) {
			return false
		}
	}
	return true
}

// all coordinates here are whole numbers, printed as integers
poly_string :: proc(poly: [][2]f64) -> string {
	sb := strings.builder_make()
	strings.write_string(&sb, "{ ")
	for v, i in poly {
		if i > 0 {
			strings.write_string(&sb, ", ")
		}
		fmt.sbprintf(&sb, "{{%d, %d}}", int(v[0]), int(v[1]))
	}
	strings.write_string(&sb, " }")
	return strings.to_string(sb)
}

py_bool :: proc(b: bool) -> string {
	return "True" if b else "False"
}

main :: proc() {
	poly := [?][2]f64{{0, 0}, {0, 2}, {1, 4}, {2, 2}, {2, 0}}
	rects := [?]Rectangle{{4, 0, 2, 2}, {1, 0, 8, 2}}
	for rect, k in rects {
		pr := rect_to_polygon(rect)
		fmt.printfln(
			"poly = %s,   rect%d = %s   =>   poly and rect%d overlap? %s",
			poly_string(poly[:]),
			k + 1,
			poly_string(pr[:]),
			k + 1,
			py_bool(polygon_overlaps_rect(poly[:], rect)),
		)
	}
}
