// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
package main

import "core:fmt"
import "core:slice"

M :: i64(2147483647)
state: i64 = 1

dice5 :: proc() -> int {
	state = state * 48271 % M
	return 1 + int(state * 5 / M)
}

check_dist :: proc(gen: proc() -> int, n_repeats: int, tolerance: f64 = 0.5) {
	occurs: map[int]int
	defer delete(occurs)
	for _ in 0 ..< n_repeats {
		occurs[gen()] += 1
	}

	expected := n_repeats / len(occurs)
	max_error := int(f64(expected) * tolerance / 100.0)
	fmt.printf("Repetitions = %d, Expected = %d\n", n_repeats, expected)
	fmt.printf("Tolerance = %v%%, Max Error = %d\n\n", tolerance, max_error)
	fmt.println("Integer   Occurrences   Error  Acceptable")
	all_acceptable := true
	keys, _ := slice.map_keys(occurs)
	defer delete(keys)
	slice.sort(keys)
	for k in keys {
		v := occurs[k]
		error := abs(v - expected)
		acceptable := "Yes" if error <= max_error else "No"
		if acceptable == "No" {
			all_acceptable = false
		}
		fmt.printf("  %d        %5d      %5d     %s\n", k, v, error, acceptable)
	}

	fmt.printf("\nAcceptable overall: %s\n", "Yes" if all_acceptable else "No")
}

main :: proc() {
	check_dist(dice5, 1_000_000)
	fmt.println()
	check_dist(dice5, 100_000)
}
