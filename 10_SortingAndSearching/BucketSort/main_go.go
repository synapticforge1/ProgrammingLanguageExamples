// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
package main

import (
	"fmt"
	"slices"
	"strings"
)

func insertionSort(bucket []float64) {
	for i := 1; i < len(bucket); i++ {
		value := bucket[i]
		j := i - 1
		for j >= 0 && value < bucket[j] {
			bucket[j+1] = bucket[j]
			j--
		}
		bucket[j+1] = value
	}
}

func bucketSort(input []float64) []float64 {
	// Find the maximum value; it and the length of the list decide which value goes into which bucket
	n := len(input)
	size := slices.Max(input) / float64(n)

	// Create n empty buckets
	buckets := make([][]float64, n)

	// Put the values into the buckets based on the size
	for _, x := range input {
		j := int(x / size)
		if j == n {
			j = n - 1
		}
		buckets[j] = append(buckets[j], x)
	}

	// Sort the values within each bucket
	for _, bucket := range buckets {
		insertionSort(bucket)
	}

	// Join the sorted buckets into a single list
	return slices.Concat(buckets...)
}

func text(numbers []float64) string {
	parts := make([]string, len(numbers))
	for i, x := range numbers {
		parts[i] = fmt.Sprintf("%.2f", x)
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

func main() {
	// The numbers must be 0 or more, with at least one above 0
	for _, input := range [][]float64{
		{1.20, 0.22, 0.43, 0.36, 0.39, 0.27},
		{29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7},
	} {
		fmt.Println("ORIGINAL LIST:")
		fmt.Println(text(input))
		fmt.Println("SORTED LIST:")
		fmt.Println(text(bucketSort(input)))
	}
}
