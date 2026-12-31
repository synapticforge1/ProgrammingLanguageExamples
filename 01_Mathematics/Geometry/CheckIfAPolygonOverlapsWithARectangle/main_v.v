// Rosetta Code: Check if a polygon overlaps with a rectangle - https://rosettacode.org/wiki/Check_if_a_polygon_overlaps_with_a_rectangle
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Vector2 {
	x f64
	y f64
}

struct Projection {
	min f64
	max f64
}

struct Rectangle {
	x f64
	y f64
	w f64
	h f64
}

fn dot(v1 Vector2, v2 Vector2) f64 {
	return v1.x * v2.x + v1.y * v2.y
}

fn get_axes(poly [][]f64) []Vector2 {
	mut axes := []Vector2{}
	for i in 0 .. poly.len {
		vector1 := Vector2{poly[i][0], poly[i][1]}
		j := if i + 1 == poly.len { 0 } else { i + 1 }
		vector2 := Vector2{poly[j][0], poly[j][1]}
		edge := Vector2{vector1.x - vector2.x, vector1.y - vector2.y}
		axes << Vector2{-edge.y, edge.x}
	}
	return axes
}

fn project_onto_axis(poly [][]f64, axis Vector2) Projection {
	mut min_val := dot(axis, Vector2{poly[0][0], poly[0][1]})
	mut max_val := min_val
	for i in 1 .. poly.len {
		p := dot(axis, Vector2{poly[i][0], poly[i][1]})
		if p < min_val {
			min_val = p
		} else if p > max_val {
			max_val = p
		}
	}
	return Projection{min_val, max_val}
}

fn projections_overlap(proj1 Projection, proj2 Projection) bool {
	return !(proj1.max < proj2.min || proj2.max < proj1.min)
}

fn rect_to_polygon(r Rectangle) [][]f64 {
	return [
		[r.x, r.y],
		[r.x, r.y + r.h],
		[r.x + r.w, r.y + r.h],
		[r.x + r.w, r.y],
	]
}

fn polygon_overlaps_rect(poly1 [][]f64, rect Rectangle) bool {
	poly2 := rect_to_polygon(rect)
	axes1 := get_axes(poly1)
	axes2 := get_axes(poly2)
	for axis in axes1 {
		if !projections_overlap(project_onto_axis(poly1, axis), project_onto_axis(poly2, axis)) {
			return false
		}
	}
	for axis in axes2 {
		if !projections_overlap(project_onto_axis(poly1, axis), project_onto_axis(poly2, axis)) {
			return false
		}
	}
	return true
}

// all coordinates here are whole numbers, printed as integers
fn poly_string(poly [][]f64) string {
	mut parts := []string{}
	for v in poly {
		parts << '{${int(v[0])}, ${int(v[1])}}'
	}
	return '{ ' + parts.join(', ') + ' }'
}

fn py_bool(b bool) string {
	return if b { 'True' } else { 'False' }
}

fn main() {
	poly := [[0.0, 0.0], [0.0, 2.0], [1.0, 4.0], [2.0, 2.0], [2.0, 0.0]]
	rect1 := Rectangle{4, 0, 2, 2}
	rect2 := Rectangle{1, 0, 8, 2}
	println('poly = ${poly_string(poly)},   rect1 = ${poly_string(rect_to_polygon(rect1))}   =>   poly and rect1 overlap? ${py_bool(polygon_overlaps_rect(poly, rect1))}')
	println('poly = ${poly_string(poly)},   rect2 = ${poly_string(rect_to_polygon(rect2))}   =>   poly and rect2 overlap? ${py_bool(polygon_overlaps_rect(poly, rect2))}')
}
