// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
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

dot :: proc(v1, v2: Vector2) -> f64 {
	return v1.x * v2.x + v1.y * v2.y
}

get_axes :: proc(poly: [][2]f64) -> [dynamic]Vector2 {
	axes: [dynamic]Vector2
	for i in 0 ..< len(poly) {
		v1 := poly[i]
		j := 0 if i + 1 == len(poly) else i + 1
		v2 := poly[j]
		edge := Vector2{v1[0] - v2[0], v1[1] - v2[1]}
		append(&axes, Vector2{-edge.y, edge.x})
	}
	return axes
}

project_onto_axis :: proc(poly: [][2]f64, axis: Vector2) -> Projection {
	min_proj := dot(axis, Vector2{poly[0][0], poly[0][1]})
	max_proj := min_proj
	for i in 1 ..< len(poly) {
		p := dot(axis, Vector2{poly[i][0], poly[i][1]})
		if p < min_proj {
			min_proj = p
		} else if p > max_proj {
			max_proj = p
		}
	}
	return Projection{min_proj, max_proj}
}

projections_overlap :: proc(proj1, proj2: Projection) -> bool {
	if proj1.max < proj2.min || proj2.max < proj1.min {
		return false
	}
	return true
}

polygons_overlap :: proc(poly1, poly2: [][2]f64) -> bool {
	axes := get_axes(poly1)
	defer delete(axes)
	axes2 := get_axes(poly2)
	defer delete(axes2)
	append(&axes, ..axes2[:])
	for axis in axes {
		proj1 := project_onto_axis(poly1, axis)
		proj2 := project_onto_axis(poly2, axis)
		if !projections_overlap(proj1, proj2) {
			return false
		}
	}
	return true
}

poly_str :: proc(poly: [][2]f64) -> string {
	sb: strings.Builder
	strings.write_string(&sb, "{")
	for p, i in poly {
		if i > 0 {
			strings.write_string(&sb, ", ")
		}
		fmt.sbprintf(&sb, "{{{}, {}}}", int(p[0]), int(p[1]))
	}
	strings.write_string(&sb, "}")
	return strings.to_string(sb)
}

report :: proc(n1: string, p1: [][2]f64, n2: string, p2: [][2]f64) {
	r := "True" if polygons_overlap(p1, p2) else "False"
	fmt.printf("%s = %s, \n%s = %s \n=> %s and %s overlap? %s\n\n", n1, poly_str(p1), n2, poly_str(p2), n1, n2, r)
}

main :: proc() {
	poly1 := [][2]f64{{0, 0}, {0, 2}, {1, 4}, {2, 2}, {2, 0}}
	poly2 := [][2]f64{{4, 0}, {4, 2}, {5, 4}, {6, 2}, {6, 0}}
	poly3 := [][2]f64{{1, 0}, {1, 2}, {5, 4}, {9, 2}, {9, 0}}

	report("poly1", poly1, "poly2", poly2)
	report("poly1", poly1, "poly3", poly3)
	report("poly2", poly2, "poly3", poly3)
}
