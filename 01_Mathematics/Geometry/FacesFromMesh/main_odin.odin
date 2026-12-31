// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Transliterated from main_ts.ts (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Edge :: [2]int

rotation_equal :: proc(a, b: []int) -> bool {
	n := len(a)
	for r in 0 ..< n {
		ok := true
		for i in 0 ..< n {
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

contains :: proc(a: []int, x: int) -> bool {
	for y in a {
		if y == x {
			return true
		}
	}
	return false
}

// Checks if two perimeters are equal by rotation or reflection.
perim_equal :: proc(p1, p2: []int) -> bool {
	if len(p1) != len(p2) {
		return false
	}
	for x in p1 {
		if !contains(p2, x) {
			return false
		}
	}
	for x in p2 {
		if !contains(p1, x) {
			return false
		}
	}
	if rotation_equal(p1, p2) {
		return true
	}
	rev: [16]int
	for x, i in p2 {
		rev[len(p2) - 1 - i] = x
	}
	return rotation_equal(p1, rev[:len(p2)])
}

sort_edges :: proc(edges: []Edge) {
	for i in 1 ..< len(edges) {
		x := edges[i]
		j := i
		for j > 0 && (x[0] < edges[j - 1][0] || (x[0] == edges[j - 1][0] && x[1] < edges[j - 1][1])) {
			edges[j] = edges[j - 1]
			j -= 1
		}
		edges[j] = x
	}
}

// Converts a collection of edges into an ordered perimeter sequence; false when the format is invalid.
edge_to_periphery :: proc(src: []Edge) -> (p: [dynamic]int, ok: bool) {
	edges := make([dynamic]Edge, len(src))
	defer delete(edges)
	copy(edges[:], src)
	sort_edges(edges[:])
	first := edges[0]
	ordered_remove(&edges, 0)
	append(&p, first[0], first[1])
	last := first[1]
	for len(edges) > 0 {
		found := false
		for ed, n in edges {
			next: int
			if ed[0] == last {
				next = ed[1]
			} else if ed[1] == last {
				next = ed[0]
			} else {
				continue
			}
			append(&p, next)
			last = next
			ordered_remove(&edges, n)
			found = true
			break
		}
		if !found {
			return p, false
		}
	}
	pop(&p)
	return p, true
}

main :: proc() {
	fmt.println("Perimeter format equality checks:")
	q := [?]int{8, 1, 3}
	r := [?]int{1, 3, 8}
	u := [?]int{18, 8, 14, 10, 12, 17, 19}
	v := [?]int{8, 14, 10, 12, 17, 19, 18}
	fmt.printfln("  Q %s R", "==" if perim_equal(q[:], r[:]) else "!=")
	fmt.printfln("  U %s V", "==" if perim_equal(u[:], v[:]) else "!=")

	fmt.println("\nEdge to perimeter format translations:")
	e := [?]Edge{{1, 11}, {7, 11}, {1, 7}}
	f := [?]Edge{{11, 23}, {1, 17}, {17, 23}, {1, 11}}
	g := [?]Edge{{8, 14}, {17, 19}, {10, 12}, {10, 14}, {12, 17}, {8, 18}, {18, 19}}
	h := [?]Edge{{1, 3}, {9, 11}, {3, 11}, {1, 11}}
	faces := [4][]Edge{e[:], f[:], g[:], h[:]}
	names := "EFGH"
	for face, k in faces {
		shown: [16]Edge
		copy(shown[:], face)
		sort_edges(shown[:len(face)])
		fmt.printf("  %c: {{", rune(names[k]))
		for i in 0 ..< len(face) {
			if i > 0 {
				fmt.print(", ")
			}
			fmt.printf("(%d, %d)", shown[i][0], shown[i][1])
		}
		fmt.println("}")
		perim, ok := edge_to_periphery(face)
		defer delete(perim)
		if ok {
			fmt.print("     -> [")
			for x, i in perim {
				if i > 0 {
					fmt.print(", ")
				}
				fmt.print(x)
			}
			fmt.println("]")
		} else {
			fmt.println("     -> >>>Error! Invalid edge format<<<")
		}
	}
}
