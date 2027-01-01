// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
import Foundation

func insertionSort(_ bucket: inout [Double]) {
    for i in bucket.indices.dropFirst() {
        let value = bucket[i]
        var j = i - 1
        while j >= 0 && value < bucket[j] {
            bucket[j + 1] = bucket[j]
            j -= 1
        }
        bucket[j + 1] = value
    }
}

func bucketSort(_ input: [Double]) -> [Double] {
    // Find the maximum value; it and the length of the list decide which value goes into which bucket
    let n = input.count
    let size = input.max()! / Double(n)

    // Create n empty buckets
    var buckets = [[Double]](repeating: [], count: n)

    // Put the values into the buckets based on the size
    for x in input {
        let j = Int(x / size)
        buckets[j != n ? j : n - 1].append(x)
    }

    // Sort the values within each bucket
    for z in buckets.indices {
        insertionSort(&buckets[z])
    }

    // Join the sorted buckets into a single list
    return buckets.flatMap { $0 }
}

func text(_ numbers: [Double]) -> String {
    return "[" + numbers.map { String(format: "%.2f", $0) }.joined(separator: ", ") + "]"
}

// The numbers must be 0 or more, with at least one above 0
let lists: [[Double]] = [[1.20, 0.22, 0.43, 0.36, 0.39, 0.27], [29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7]]
for input in lists {
    print("ORIGINAL LIST:")
    print(text(input))
    print("SORTED LIST:")
    print(text(bucketSort(input)))
}
