// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.
#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

// each value rounded to 14 significant digits (D74): the C library's "%.14g" rounds an exact tie to the even digit (strsci rounds it up); ".0" on a whole number; zero prints as 0.0
fn fmt(x f64) string {
	if x == 0 {
		return '0.0'
	}
	mut buf := [64]u8{}
	mut s := ''
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.14g', x)
		s = cstring_to_vstring(&char(&buf[0]))
	}
	if !s.contains('.') && !s.contains('e') {
		return s + '.0'
	}
	return s
}

fn imin(a int, b int) int {
	return if a < b { a } else { b }
}

fn imax(a int, b int) int {
	return if a < b { b } else { a }
}

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
fn subdivide(pts [][]f64, faces [][]int) ([][]f64, [][]int) {
	np := pts.len
	nf := faces.len

	// face point: average of the face's points
	mut fp := [][]f64{}
	for f in 0 .. nf {
		mut p := []f64{len: 3}
		for j in 0 .. 3 {
			mut s := 0.0
			for k in 0 .. 4 {
				s += pts[faces[f][k]][j]
			}
			p[j] = s / 4
		}
		fp << p
	}

	// edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
	mut keys := []int{}
	for f in 0 .. nf {
		for k in 0 .. 4 {
			a := faces[f][k]
			b := faces[f][(k + 1) % 4]
			keys << (imin(a, b) * 1000 + imax(a, b)) * 1000 + f
		}
	}
	keys.sort()
	mut elo := []int{}
	mut ehi := []int{}
	mut ec := [][]f64{}
	mut ep := [][]f64{}
	mut i := 0
	for i < keys.len {
		lo := keys[i] / 1000000
		hi := keys[i] / 1000 % 1000
		f1 := keys[i] % 1000
		mut f2 := f1
		if i + 1 < keys.len && keys[i + 1] / 1000 == keys[i] / 1000 {
			f2 = keys[i + 1] % 1000
			i += 2
		} else {
			i += 1
		}
		mut c := []f64{len: 3}
		mut p := []f64{len: 3}
		for j in 0 .. 3 {
			s := pts[lo][j] + pts[hi][j]
			c[j] = s / 2
			t := fp[f1][j] + fp[f2][j]
			cfp := t / 2
			u := c[j] + cfp
			p[j] = u / 2
		}
		elo << lo
		ehi << hi
		ec << c
		ep << p
	}
	ne := elo.len

	// sums of the face points and of the edge centers around each point
	mut tf := [][]f64{len: np, init: []f64{len: 3}}
	mut te := [][]f64{len: np, init: []f64{len: 3}}
	mut cf := []int{len: np}
	mut ce := []int{len: np}
	for f in 0 .. nf {
		for k in 0 .. 4 {
			v := faces[f][k]
			for j in 0 .. 3 {
				tf[v][j] = tf[v][j] + fp[f][j]
			}
			cf[v]++
		}
	}
	for e in 0 .. ne {
		for v in [elo[e], ehi[e]] {
			for j in 0 .. 3 {
				te[v][j] = te[v][j] + ec[e][j]
			}
			ce[v]++
		}
	}

	// new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
	mut new_p := [][]f64{}
	for v in 0 .. np {
		n := f64(cf[v])
		m1 := (n - 3.0) / n
		m2 := 1.0 / n
		m3 := 2.0 / n
		mut q := []f64{len: 3}
		for j in 0 .. 3 {
			afp := tf[v][j] / f64(cf[v])
			ame := te[v][j] / f64(ce[v])
			p1 := pts[v][j] * m1
			p2 := afp * m2
			p3 := ame * m3
			p4 := p1 + p2
			q[j] = p4 + p3
		}
		new_p << q
	}
	for p in fp {
		new_p << p
	}
	for p in ep {
		new_p << p
	}

	// each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
	mut new_f := [][]int{}
	for f in 0 .. nf {
		mut q := []int{len: 4}
		mut ed := []int{len: 4, init: -1}
		for k in 0 .. 4 {
			a := faces[f][k]
			b := faces[f][(k + 1) % 4]
			lo := imin(a, b)
			hi := imax(a, b)
			q[k] = a
			for e in 0 .. ne {
				if elo[e] == lo && ehi[e] == hi {
					ed[k] = np + nf + e
					break
				}
			}
		}
		for k in 0 .. 4 {
			new_f << [q[k], ed[k], np + f, ed[(k + 3) % 4]]
		}
	}
	return new_p, new_f
}

fn main() {
	mut points := [
		[-1.0, 1.0, 1.0],
		[-1.0, -1.0, 1.0],
		[1.0, -1.0, 1.0],
		[1.0, 1.0, 1.0],
		[1.0, -1.0, -1.0],
		[1.0, 1.0, -1.0],
		[-1.0, -1.0, -1.0],
		[-1.0, 1.0, -1.0],
	]
	mut faces := [
		[0, 1, 2, 3],
		[3, 2, 4, 5],
		[5, 4, 6, 7],
		[7, 0, 3, 5],
		[7, 6, 1, 0],
		[6, 1, 2, 4],
	]
	println('Catmull-Clark subdivision of a cube, 2 iterations')
	for it in 1 .. 3 {
		points, faces = subdivide(points, faces)
		println('iteration ${it}: ${points.len} points, ${faces.len} faces')
	}
	println('points')
	for i, p in points {
		println('${i} ${fmt(p[0])} ${fmt(p[1])} ${fmt(p[2])}')
	}
	println('faces')
	for i, f in faces {
		println('${i} ${f[0]} ${f[1]} ${f[2]} ${f[3]}')
	}
}
