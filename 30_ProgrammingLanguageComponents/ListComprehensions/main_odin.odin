// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no list comprehensions: Triples1 is nested loops appending to a dynamic array, Triples2 calls a
// procedure value (a bind), and Triples3 builds every ordered candidate and then filters.
package main

import "core:fmt"
import "core:strings"

Triple :: [3]int

show :: proc(label: string, ts: []Triple) {
	sb: strings.Builder
	defer strings.builder_destroy(&sb)
	for t, i in ts {
		if i > 0 {
			strings.write_string(&sb, ", ")
		}
		fmt.sbprintf(&sb, "(%d, %d, %d)", t[0], t[1], t[2])
	}
	fmt.printf("%s: [%s]\n", label, strings.to_string(sb))
}

bind_triples :: proc(n: int, out: ^[dynamic]Triple, emit: proc(out: ^[dynamic]Triple, x, y, z: int)) {
	for x in 1 ..= n {
		for y in x ..= n {
			for z in y ..= n {
				if x * x + y * y == z * z {
					emit(out, x, y, z)
				}
			}
		}
	}
}

collect :: proc(out: ^[dynamic]Triple, x, y, z: int) {
	append(out, Triple{x, y, z})
}

main :: proc() {
	n := 20

	t1: [dynamic]Triple
	defer delete(t1)
	for x in 1 ..= n {
		for y in x ..= n {
			for z in y ..= n {
				if x * x + y * y == z * z {
					append(&t1, Triple{x, y, z})
				}
			}
		}
	}
	show("Triples1", t1[:])

	t2: [dynamic]Triple
	defer delete(t2)
	bind_triples(n, &t2, collect)
	show("Triples2", t2[:])

	all: [dynamic]Triple
	defer delete(all)
	for a in 1 ..= n {
		for b in 1 ..= n {
			for c in 1 ..= n {
				append(&all, Triple{a, b, c})
			}
		}
	}
	t3: [dynamic]Triple
	defer delete(t3)
	for t in all {
		if t[0] * t[0] + t[1] * t[1] == t[2] * t[2] && t[0] <= t[1] && t[1] <= t[2] {
			append(&t3, t)
		}
	}
	show("Triples3", t3[:])
}
