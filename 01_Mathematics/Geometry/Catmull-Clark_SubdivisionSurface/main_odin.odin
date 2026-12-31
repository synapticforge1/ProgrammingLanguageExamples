// Rosetta Code: Catmull–Clark subdivision surface - https://rosettacode.org/wiki/Catmull%E2%80%93Clark_subdivision_surface
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The mesh is a list of points and a list of quad faces (indexes into the points), as in the Python and Go solutions.
package main

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

MAXP :: 128
MAXF :: 128
MAXE :: 256

Mesh :: struct {
	p:  [MAXP][3]f64,
	f:  [MAXF][4]int,
	np: int,
	nf: int,
}

// each value rounded to 14 significant digits (D74): scientific text with 13 digits after the point, read back;
// %v prints the shortest form, and a whole number gets ".0"; zero prints as 0.0
fmt14 :: proc(x: f64) -> string {
	if x == 0 {
		return "0.0"
	}
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	s := fmt.tprintf("%v", v)
	if !strings.contains(s, ".") && !strings.contains(s, "e") {
		return fmt.tprintf("%s.0", s)
	}
	return s
}

// one Catmull-Clark step: face points, edge points, new vertex points, then four quads per quad
subdivide :: proc(m: ^Mesh, o: ^Mesh) {
	np := m.np
	nf := m.nf
	fp: [MAXF][3]f64
	keys: [4 * MAXF]int
	elo, ehi: [MAXE]int
	ec, ep: [MAXE][3]f64
	tf, te: [MAXP][3]f64
	cf, ce: [MAXP]int
	nk := 0
	ne := 0

	// face point: average of the face's points
	for f in 0 ..< nf {
		for j in 0 ..< 3 {
			s := 0.0
			for k in 0 ..< 4 {
				s += m.p[m.f[f][k]][j]
			}
			fp[f][j] = s / 4
		}
	}

	// edges as sorted keys (low point, high point, face); an edge shared by two faces is merged
	for f in 0 ..< nf {
		for k in 0 ..< 4 {
			a := m.f[f][k]
			b := m.f[f][(k + 1) % 4]
			keys[nk] = (min(a, b) * 1000 + max(a, b)) * 1000 + f
			nk += 1
		}
	}
	slice.sort(keys[:nk])
	i := 0
	for i < nk {
		lo := keys[i] / 1000000
		hi := keys[i] / 1000 % 1000
		f1 := keys[i] % 1000
		f2 := f1
		if i + 1 < nk && keys[i + 1] / 1000 == keys[i] / 1000 {
			f2 = keys[i + 1] % 1000
			i += 2
		} else {
			i += 1
		}
		elo[ne] = lo
		ehi[ne] = hi
		for j in 0 ..< 3 {
			s := m.p[lo][j] + m.p[hi][j]
			ec[ne][j] = s / 2
			t := fp[f1][j] + fp[f2][j]
			cfp := t / 2
			u := ec[ne][j] + cfp
			ep[ne][j] = u / 2
		}
		ne += 1
	}

	// sums of the face points and of the edge centers around each point
	for f in 0 ..< nf {
		for k in 0 ..< 4 {
			v := m.f[f][k]
			for j in 0 ..< 3 {
				tf[v][j] = tf[v][j] + fp[f][j]
			}
			cf[v] += 1
		}
	}
	for e in 0 ..< ne {
		for w in 0 ..< 2 {
			v := elo[e] if w == 0 else ehi[e]
			for j in 0 ..< 3 {
				te[v][j] = te[v][j] + ec[e][j]
			}
			ce[v] += 1
		}
	}

	// new position of each old point: (n-3)/n * old + 1/n * avg face points + 2/n * avg mid edges
	for v in 0 ..< np {
		n := f64(cf[v])
		m1 := (n - 3.0) / n
		m2 := 1.0 / n
		m3 := 2.0 / n
		for j in 0 ..< 3 {
			afp := tf[v][j] / f64(cf[v])
			ame := te[v][j] / f64(ce[v])
			p1 := m.p[v][j] * m1
			p2 := afp * m2
			p3 := ame * m3
			p4 := p1 + p2
			o.p[v][j] = p4 + p3
		}
	}
	for f in 0 ..< nf {
		o.p[np + f] = fp[f]
	}
	for e in 0 ..< ne {
		o.p[np + nf + e] = ep[e]
	}
	o.np = np + nf + ne

	// each quad (a,b,c,d) becomes (a,ab,face,da), (b,bc,face,ab), (c,cd,face,bc), (d,da,face,cd)
	for f in 0 ..< nf {
		q, ed: [4]int
		for k in 0 ..< 4 {
			a := m.f[f][k]
			b := m.f[f][(k + 1) % 4]
			lo := min(a, b)
			hi := max(a, b)
			q[k] = a
			ed[k] = -1
			for e in 0 ..< ne {
				if elo[e] == lo && ehi[e] == hi {
					ed[k] = np + nf + e
					break
				}
			}
		}
		for k in 0 ..< 4 {
			o.f[4 * f + k] = {q[k], ed[k], np + f, ed[(k + 3) % 4]}
		}
	}
	o.nf = 4 * nf
}

main :: proc() {
	a, b: Mesh
	cube := [8][3]f64{
		{-1.0, 1.0, 1.0}, {-1.0, -1.0, 1.0}, {1.0, -1.0, 1.0}, {1.0, 1.0, 1.0},
		{1.0, -1.0, -1.0}, {1.0, 1.0, -1.0}, {-1.0, -1.0, -1.0}, {-1.0, 1.0, -1.0},
	}
	quads := [6][4]int{
		{0, 1, 2, 3}, {3, 2, 4, 5}, {5, 4, 6, 7}, {7, 0, 3, 5}, {7, 6, 1, 0}, {6, 1, 2, 4},
	}
	for p, i in cube {
		a.p[i] = p
	}
	for q, i in quads {
		a.f[i] = q
	}
	a.np = 8
	a.nf = 6
	cur := &a
	nxt := &b

	fmt.println("Catmull-Clark subdivision of a cube, 2 iterations")
	for it in 1 ..= 2 {
		subdivide(cur, nxt)
		cur, nxt = nxt, cur
		fmt.printfln("iteration %d: %d points, %d faces", it, cur.np, cur.nf)
	}
	fmt.println("points")
	for i in 0 ..< cur.np {
		fmt.printfln("%d %s %s %s", i, fmt14(cur.p[i][0]), fmt14(cur.p[i][1]), fmt14(cur.p[i][2]))
	}
	fmt.println("faces")
	for i in 0 ..< cur.nf {
		fmt.printfln("%d %d %d %d %d", i, cur.f[i][0], cur.f[i][1], cur.f[i][2], cur.f[i][3])
	}
}
