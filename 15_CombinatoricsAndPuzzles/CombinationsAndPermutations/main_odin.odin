// Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

perm :: proc(n, k: f64) -> f64 {
	result := 1.0
	i := 0.0
	for i < k {
		result *= n - i
		i += 1.0
	}
	return result
}

comb :: proc(n, k: f64) -> f64 {
	return perm(n, k) / perm(k, k)
}

main :: proc() {
	p := 12.0
	c := 60.0
	j := 1.0
	k := 10.0
	for j < p {
		fmt.printf("P(%.1f,%.1f) = %d\n", p, j, i64(perm(p, j)))
		j += 1.0
	}
	for k < c {
		fmt.printf("C(%.1f,%.1f) = %d\n", c, k, i64(comb(c, k)))
		k += 10.0
	}
}
