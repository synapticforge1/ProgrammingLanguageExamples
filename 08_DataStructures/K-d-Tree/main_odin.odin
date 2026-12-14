// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"

KdNode :: struct {
	x:     [3]f64,
	left:  int,
	right: int,
}

Result :: struct {
	nearest:       int,
	dist_sqd:      f64,
	nodes_visited: int,
}

dist :: proc(a, b: ^KdNode, dim: int) -> f64 {
	d: f64 = 0
	for i in 0 ..< dim {
		t := a.x[i] - b.x[i]
		d += t * t
	}
	return d
}

// quickselect: the element that belongs at the middle of [start, end) on coordinate idx
find_median :: proc(t: []KdNode, start_in, end_in, idx: int) -> int {
	start, end := start_in, end_in
	if end <= start {return -1}
	if end == start + 1 {return start}

	md := start + (end - start) / 2
	for {
		pivot := t[md].x[idx]

		t[md], t[end - 1] = t[end - 1], t[md]
		store := start
		for p in start ..< end {
			if t[p].x[idx] < pivot {
				if p != store {
					t[p], t[store] = t[store], t[p]
				}
				store += 1
			}
		}
		t[store], t[end - 1] = t[end - 1], t[store]

		// median has duplicate values
		if t[store].x[idx] == t[md].x[idx] {return md}

		if store > md {
			end = store
		} else {
			start = store
		}
	}
}

make_tree :: proc(t: []KdNode, start, end, i_in, dim: int) -> int {
	i := i_in
	if end <= start {return -1}

	n := find_median(t, start, end, i)
	if n >= 0 {
		i = (i + 1) % dim
		t[n].left = make_tree(t, start, n, i, dim)
		t[n].right = make_tree(t, n + 1, end, i, dim)
	}
	return n
}

// Moore's table 6.4: nearest node, its squared distance and the nodes visited
nn :: proc(t: []KdNode, kd: int, target: ^KdNode, s, dim: int, max_dist_sqd: f64) -> Result {
	if kd < 0 {return Result{-1, math.INF_F64, 0}}

	nodes_visited := 1
	nearer, further := t[kd].right, t[kd].left
	if target.x[s] <= t[kd].x[s] {
		nearer, further = t[kd].left, t[kd].right
	}
	s2 := (s + 1) % dim
	r := nn(t, nearer, target, s2, dim, max_dist_sqd)
	nodes_visited += r.nodes_visited

	m := max_dist_sqd
	if r.dist_sqd < m {m = r.dist_sqd}
	d := t[kd].x[s] - target.x[s]
	d *= d
	if d > m {
		r.nodes_visited = nodes_visited
		return r
	}
	d = dist(&t[kd], target, dim)
	if d < r.dist_sqd {
		r.nearest = kd
		r.dist_sqd = d
		m = d
	}
	u := nn(t, further, target, s2, dim, m)
	nodes_visited += u.nodes_visited
	if u.dist_sqd < r.dist_sqd {
		r.nearest = u.nearest
		r.dist_sqd = u.dist_sqd
	}
	r.nodes_visited = nodes_visited
	return r
}

// minstd generator (start 1), so every language gets the same points
state: i64 = 1

rand1 :: proc() -> f64 {
	state = state * 48271 % 2147483647
	return f64(state) / 2147483647.0
}

print_pt :: proc(label: string, x: [3]f64, dim: int) {
	fmt.printf("%s[", label)
	for i in 0 ..< dim {
		if i > 0 {fmt.printf(", ")}
		fmt.printf("%.6f", x[i])
	}
	fmt.printf("]\n")
}

show_nearest :: proc(heading: string, t: []KdNode, root: int, target: ^KdNode, dim: int) {
	r := nn(t, root, target, 0, dim, math.INF_F64)
	fmt.printf("%s:\n", heading)
	print_pt("Point:            ", target.x, dim)
	print_pt("Nearest neighbor: ", t[r.nearest].x, dim)
	fmt.printf("Distance:         %.6f\n", math.sqrt(r.dist_sqd))
	fmt.printf("Nodes visited:    %d\n\n", r.nodes_visited)
}

main :: proc() {
	wp := [6]KdNode {
		{{2, 3, 0}, -1, -1},
		{{5, 4, 0}, -1, -1},
		{{9, 6, 0}, -1, -1},
		{{4, 7, 0}, -1, -1},
		{{8, 1, 0}, -1, -1},
		{{7, 2, 0}, -1, -1},
	}
	test_node := KdNode{{9, 2, 0}, -1, -1}

	root := make_tree(wp[:], 0, 6, 0, 2)
	show_nearest("Wikipedia example data", wp[:], root, &test_node, 2)

	cloud := make([]KdNode, 1000)
	for i in 0 ..< 1000 {
		for j in 0 ..< 3 {
			cloud[i].x[j] = rand1()
		}
		cloud[i].left = -1
		cloud[i].right = -1
	}
	root = make_tree(cloud, 0, 1000, 0, 3)
	for j in 0 ..< 3 {
		test_node.x[j] = rand1()
	}
	show_nearest("k-d tree with 1000 random 3D points", cloud, root, &test_node, 3)
	delete(cloud)
}
