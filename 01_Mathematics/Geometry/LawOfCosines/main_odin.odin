// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:slice"
import "core:strings"

Triple :: [3]int

isqrt :: proc(n: int) -> int {
	r := int(math.sqrt(f64(n)))
	for r * r > n {r -= 1}
	for (r + 1) * (r + 1) <= n {r += 1}
	return r
}

// The sorted triples (a <= b <= c) of sides 1..n with a*a + b*b + coeff*a*b == c*c, lowest first.
triples :: proc(n, coeff: int) -> [dynamic]Triple {
	found: [dynamic]Triple
	for a in 1 ..= n {
		for b in 1 ..= a {
			c2 := a * a + b * b + coeff * a * b
			c := isqrt(c2)
			if c <= n && c * c == c2 {
				t := Triple{a, b, c}
				slice.sort(t[:])
				append(&found, t)
			}
		}
	}
	slice.sort_by(found[:], proc(x, y: Triple) -> bool {
		for i in 0 ..< 3 {
			if x[i] != y[i] {return x[i] < y[i]}
		}
		return false
	})
	return found
}

main :: proc() {
	fmt.println("Integer triangular triples for sides 1..13:")
	angles := [3]int{90, 60, 120}
	coeffs := [3]int{0, -1, 1}
	for k in 0 ..< 3 {
		t := triples(13, coeffs[k])
		sb: strings.Builder
		for x, i in t {
			if i > 0 {strings.write_string(&sb, ", ")}
			fmt.sbprintf(&sb, "(%d, %d, %d)", x[0], x[1], x[2])
		}
		fmt.printfln("  %3d degrees has %d solutions:\n    [%s]", angles[k], len(t), strings.to_string(sb))
	}
	t60 := triples(10000, -1)
	count := 0
	for x in t60 {
		if x[0] != x[1] || x[1] != x[2] {count += 1}
	}
	fmt.printfln("Extra credit: %d", count)
}
