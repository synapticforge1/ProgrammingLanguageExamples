// Rosetta Code: K-d tree - https://rosettacode.org/wiki/K-d_tree
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The tree is built as in the RC solution. The search is Moore's table 6.4, as in main_py.py, so that the
// visited-node count is the same in every language (the RC search counts nodes differently).
import math

struct Kd {
	mut:
	pts   [][]f64
	left  []int
	pts_of_node []int
	right []int
	axis  []int
}

fn (mut t Kd) build(idxs []int, depth int, dims int) int {
	if idxs.len == 0 {
		return -1
	}
	axis := depth % dims
	// Simple selection of the median by repeated min extraction
	// (data sets here are small; clarity over asymptotics).
	mut pool := idxs.clone()
	mut ordered := []int{}
	for pool.len > 0 {
		mut best := 0
		for i in 1 .. pool.len {
			if t.pts[pool[i]][axis] < t.pts[pool[best]][axis] {
				best = i
			}
		}
		ordered << pool[best]
		pool.delete(best)
	}
	med := ordered.len / 2
	me := ordered[med]
	t.left << -1
	t.right << -1
	t.axis << axis
	// Node ids are assigned in creation order; store point index in
	// a parallel slice encoded by position: we keep a map from node
	// id to point index via pts_of_node.
	t.pts_of_node << me
	node_id := t.axis.len - 1
	l := t.build(ordered[..med], depth + 1, dims)
	r := t.build(ordered[med + 1..], depth + 1, dims)
	t.left[node_id] = l
	t.right[node_id] = r
	return node_id
}

struct Res {
	nearest int
	dist_sqd f64
	nodes int
}

fn dist2(a []f64, b []f64) f64 {
	mut s := 0.0
	for i in 0 .. a.len {
		d := a[i] - b[i]
		s += d * d
	}
	return s
}

// Moore's table 6.4, with a count of the nodes visited (as in main_py.py).
fn (t Kd) nn(node int, target []f64, max_dist_sqd f64) Res {
	if node == -1 {
		return Res{-1, math.inf(1), 0}
	}
	mut nodes := 1
	s := t.axis[node]
	pivot := t.pts[t.pts_of_node[node]]
	nearer, further := if target[s] <= pivot[s] { t.left[node], t.right[node] } else { t.right[node], t.left[node] }
	mut r := t.nn(nearer, target, max_dist_sqd)
	nodes += r.nodes
	mut m := if r.dist_sqd < max_dist_sqd { r.dist_sqd } else { max_dist_sqd }
	mut d := pivot[s] - target[s]
	d *= d
	if d > m {
		return Res{r.nearest, r.dist_sqd, nodes}
	}
	d = dist2(pivot, target)
	if d < r.dist_sqd {
		r = Res{t.pts_of_node[node], d, 0}
		m = d
	}
	t2 := t.nn(further, target, m)
	nodes += t2.nodes
	if t2.dist_sqd < r.dist_sqd {
		r = Res{t2.nearest, t2.dist_sqd, 0}
	}
	return Res{r.nearest, r.dist_sqd, nodes}
}

fn fmt_pt(p []f64) string {
	mut parts := []string{}
	for v in p {
		parts << '${v:.6f}'
	}
	return '[' + parts.join(', ') + ']'
}

fn show_nearest(heading string, t Kd, root int, target []f64) {
	r := t.nn(root, target, math.inf(1))
	println('${heading}:')
	println('Point:            ${fmt_pt(target)}')
	println('Nearest neighbor: ${fmt_pt(t.pts[r.nearest])}')
	println('Distance:         ${math.sqrt(r.dist_sqd):.6f}')
	println('Nodes visited:    ${r.nodes}')
	println('')
}

// minstd generator (start 1), so every language gets the same points.
struct Rng {
mut:
	state i64 = 1
}

fn (mut r Rng) next() f64 {
	r.state = r.state * 48271 % 2147483647
	return f64(r.state) / 2147483647.0
}

fn main() {
	// Wikipedia example.
	mut t := Kd{
		pts: [[2.0, 3], [5.0, 4], [9.0, 6], [4.0, 7], [8.0, 1], [7.0, 2]]
	}
	root := t.build([0, 1, 2, 3, 4, 5], 0, 2)
	show_nearest('Wikipedia example data', t, root, [9.0, 2])
	// 1000 random 3-d points.
	mut rng := Rng{}
	mut pts := [][]f64{}
	for _ in 0 .. 1000 {
		x := rng.next()
		y := rng.next()
		z := rng.next()
		pts << [x, y, z]
	}
	qx := rng.next()
	qy := rng.next()
	qz := rng.next()
	query := [qx, qy, qz]
	mut t3 := Kd{
		pts: pts
	}
	mut idxs := []int{}
	for i in 0 .. 1000 {
		idxs << i
	}
	root3 := t3.build(idxs, 0, 3)
	show_nearest('k-d tree with 1000 random 3D points', t3, root3, query)
}
