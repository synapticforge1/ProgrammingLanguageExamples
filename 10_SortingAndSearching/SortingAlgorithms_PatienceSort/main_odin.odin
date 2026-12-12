// Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

patience_sort :: proc(arr: []int) -> []int {
	size := len(arr)
	decks := make([]int, size * size)
	count := make([]int, size)
	sorted := make([]int, size)
	defer delete(decks)
	defer delete(count)

	for i in 0 ..< size {
		for j in 0 ..< size {
			if count[j] == 0 || decks[j * size + count[j] - 1] >= arr[i] {
				decks[j * size + count[j]] = arr[i]
				count[j] += 1
				break
			}
		}
	}

	min := decks[count[0] - 1]
	picked := 0

	for i in 0 ..< size {
		for j in 0 ..< size {
			if count[j] > 0 && decks[j * size + count[j] - 1] < min {
				min = decks[j * size + count[j] - 1]
				picked = j
			}
		}
		sorted[i] = min
		count[picked] -= 1

		for j in 0 ..< size {
			if count[j] > 0 {
				min = decks[j * size + count[j] - 1]
				picked = j
				break
			}
		}
	}
	return sorted
}

print_array :: proc(a: []int) {
	for v, i in a {
		fmt.printf("%d%s", v, i == len(a) - 1 ? "\n" : " ")
	}
}

main :: proc() {
	arr := [?]int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	print_array(arr[:])
	sorted := patience_sort(arr[:])
	defer delete(sorted)
	print_array(sorted)
}
