// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
import arrays

fn insertion_sort(mut bucket []f64) {
	for i in 1 .. bucket.len {
		value := bucket[i]
		mut j := i - 1
		for j >= 0 && value < bucket[j] {
			bucket[j + 1] = bucket[j]
			j--
		}
		bucket[j + 1] = value
	}
}

fn bucket_sort(input []f64) ![]f64 {
	// Find the maximum value; it and the length of the list decide which value goes into which bucket
	n := input.len
	size := arrays.max(input)! / f64(n)

	// Create n empty buckets
	mut buckets := [][]f64{len: n}

	// Put the values into the buckets based on the size
	for x in input {
		j := int(x / size)
		buckets[if j != n { j } else { n - 1 }] << x
	}

	// Sort the values within each bucket
	for mut bucket in buckets {
		insertion_sort(mut bucket)
	}

	// Join the sorted buckets into a single list
	return arrays.flatten(buckets)
}

fn text(numbers []f64) string {
	return '[' + numbers.map('${it:.2f}').join(', ') + ']'
}

fn main() {
	// The numbers must be 0 or more, with at least one above 0
	for input in [[1.20, 0.22, 0.43, 0.36, 0.39, 0.27],
		[29.0, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7]] {
		println('ORIGINAL LIST:')
		println(text(input))
		println('SORTED LIST:')
		println(text(bucket_sort(input)!))
	}
}
