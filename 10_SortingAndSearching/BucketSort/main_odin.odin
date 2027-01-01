// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
package main

import "core:fmt"

insertion_sort :: proc(bucket: []f64) {
	for i in 1 ..< len(bucket) {
		value := bucket[i]
		j := i - 1
		for j >= 0 && value < bucket[j] {
			bucket[j + 1] = bucket[j]
			j -= 1
		}
		bucket[j + 1] = value
	}
}

bucket_sort :: proc(input: []f64) -> []f64 {
	// Find the maximum value; it and the length of the list decide which value goes into which bucket
	n := len(input)
	max_value := input[0]
	for x in input {
		max_value = max(max_value, x)
	}
	size := max_value / f64(n)

	// Create n empty buckets
	buckets := make([][dynamic]f64, n)
	defer delete(buckets)

	// Put the values into the buckets based on the size
	for x in input {
		j := int(x / size)
		if j == n {
			j = n - 1
		}
		append(&buckets[j], x)
	}

	// Sort the values within each bucket
	for bucket in buckets {
		insertion_sort(bucket[:])
	}

	// Join the sorted buckets into a single list
	output := make([dynamic]f64, 0, n)
	for bucket in buckets {
		append(&output, ..bucket[:])
		delete(bucket)
	}
	return output[:]
}

show :: proc(numbers: []f64) {
	fmt.print("[")
	for x, i in numbers {
		if i > 0 {
			fmt.print(", ")
		}
		fmt.printf("%.2f", x)
	}
	fmt.println("]")
}

main :: proc() {
	// The numbers must be 0 or more, with at least one above 0
	lists := [][]f64{{1.20, 0.22, 0.43, 0.36, 0.39, 0.27}, {29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7}}
	for input in lists {
		fmt.println("ORIGINAL LIST:")
		show(input)
		fmt.println("SORTED LIST:")
		sorted := bucket_sort(input)
		show(sorted)
		delete(sorted)
	}
}
