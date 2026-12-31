// Rosetta Code: Check if two polygons overlap - https://rosettacode.org/wiki/Check_if_two_polygons_overlap
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Vector2 {
	x f64
	y f64
}

struct Projection {
	min f64
	max f64
}

fn dot(v1 Vector2, v2 Vector2) f64 {
	return v1.x * v2.x + v1.y * v2.y
}

fn get_axes(poly [][]f64) []Vector2 {
	mut axes := []Vector2{}
	for i in 0 .. poly.len {
		v1 := poly[i]
		j := if i + 1 == poly.len { 0 } else { i + 1 }
		v2 := poly[j]
		edge := Vector2{v1[0] - v2[0], v1[1] - v2[1]}
		axes << Vector2{-edge.y, edge.x}
	}
	return axes
}

fn project_onto_axis(poly [][]f64, axis Vector2) Projection {
	mut min_proj := dot(axis, Vector2{poly[0][0], poly[0][1]})
	mut max_proj := min_proj
	for i in 1 .. poly.len {
		p := dot(axis, Vector2{poly[i][0], poly[i][1]})
		if p < min_proj {
			min_proj = p
		} else if p > max_proj {
			max_proj = p
		}
	}
	return Projection{min_proj, max_proj}
}

fn projections_overlap(proj1 Projection, proj2 Projection) bool {
	if proj1.max < proj2.min || proj2.max < proj1.min {
		return false
	}
	return true
}

fn polygons_overlap(poly1 [][]f64, poly2 [][]f64) bool {
	mut axes := get_axes(poly1)
	axes << get_axes(poly2)
	for axis in axes {
		proj1 := project_onto_axis(poly1, axis)
		proj2 := project_onto_axis(poly2, axis)
		if !projections_overlap(proj1, proj2) {
			return false
		}
	}
	return true
}

fn poly_str(poly [][]f64) string {
	mut parts := []string{}
	for p in poly {
		parts << '{${int(p[0])}, ${int(p[1])}}'
	}
	return '{' + parts.join(', ') + '}'
}

fn report(n1 string, p1 [][]f64, n2 string, p2 [][]f64) {
	r := if polygons_overlap(p1, p2) { 'True' } else { 'False' }
	println('${n1} = ${poly_str(p1)}, \n${n2} = ${poly_str(p2)} \n=> ${n1} and ${n2} overlap? ${r}\n')
}

fn main() {
	poly1 := [[0.0, 0.0], [0.0, 2.0], [1.0, 4.0], [2.0, 2.0], [2.0, 0.0]]
	poly2 := [[4.0, 0.0], [4.0, 2.0], [5.0, 4.0], [6.0, 2.0], [6.0, 0.0]]
	poly3 := [[1.0, 0.0], [1.0, 2.0], [5.0, 4.0], [9.0, 2.0], [9.0, 0.0]]

	report('poly1', poly1, 'poly2', poly2)
	report('poly1', poly1, 'poly3', poly3)
	report('poly2', poly2, 'poly3', poly3)
}
