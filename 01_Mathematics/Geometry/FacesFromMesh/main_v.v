// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Transliterated from main_ts.ts (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Edge {
	a int
	b int
}

fn rotation_equal(a []int, b []int) bool {
	n := a.len
	for r in 0 .. n {
		mut ok := true
		for i in 0 .. n {
			if a[(r + i) % n] != b[i] {
				ok = false
				break
			}
		}
		if ok {
			return true
		}
	}
	return false
}

// Checks if two perimeters are equal by rotation or reflection.
fn perim_equal(p1 []int, p2 []int) bool {
	if p1.len != p2.len {
		return false
	}
	for x in p1 {
		if x !in p2 {
			return false
		}
	}
	for x in p2 {
		if x !in p1 {
			return false
		}
	}
	if rotation_equal(p1, p2) {
		return true
	}
	return rotation_equal(p1, p2.reverse())
}

fn sorted_edges(e []Edge) []Edge {
	mut edges := e.clone()
	edges.sort_with_compare(fn (x &Edge, y &Edge) int {
		if x.a != y.a {
			return if x.a < y.a { -1 } else { 1 }
		}
		if x.b != y.b {
			return if x.b < y.b { -1 } else { 1 }
		}
		return 0
	})
	return edges
}

// Converts a collection of edges into an ordered perimeter sequence; none when the format is invalid.
fn edge_to_periphery(e []Edge) ?[]int {
	mut edges := sorted_edges(e)
	if edges.len == 0 {
		return []int{}
	}
	first := edges[0]
	edges.delete(0)
	mut p := [first.a, first.b]
	mut last := first.b
	for edges.len > 0 {
		mut found := false
		for n in 0 .. edges.len {
			i := edges[n].a
			j := edges[n].b
			if i == last {
				p << j
				last = j
				edges.delete(n)
				found = true
				break
			} else if j == last {
				p << i
				last = i
				edges.delete(n)
				found = true
				break
			}
		}
		if !found {
			return none
		}
	}
	p.delete_last()
	return p
}

fn list_text(p []int) string {
	return '[' + p.map(it.str()).join(', ') + ']'
}

fn main() {
	println('Perimeter format equality checks:')
	println('  Q ' + (if perim_equal([8, 1, 3], [1, 3, 8]) { '==' } else { '!=' }) + ' R')
	println('  U ' + (if perim_equal([18, 8, 14, 10, 12, 17, 19], [8, 14, 10, 12, 17, 19, 18]) {
		'=='
	} else {
		'!='
	}) + ' V')

	println('\nEdge to perimeter format translations:')
	names := ['E', 'F', 'G', 'H']
	faces := [
		[Edge{1, 11}, Edge{7, 11}, Edge{1, 7}],
		[Edge{11, 23}, Edge{1, 17}, Edge{17, 23}, Edge{1, 11}],
		[Edge{8, 14}, Edge{17, 19}, Edge{10, 12}, Edge{10, 14}, Edge{12, 17}, Edge{8, 18},
			Edge{18, 19}],
		[Edge{1, 3}, Edge{9, 11}, Edge{3, 11}, Edge{1, 11}],
	]
	for k, edges in faces {
		shown := sorted_edges(edges).map('(${it.a}, ${it.b})').join(', ')
		println('  ${names[k]}: {${shown}}')
		if p := edge_to_periphery(edges) {
			println('     -> ${list_text(p)}')
		} else {
			println('     -> >>>Error! Invalid edge format<<<')
		}
	}
}
