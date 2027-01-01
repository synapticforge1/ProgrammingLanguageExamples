// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
import std.algorithm, std.stdio;

void insertionSort(double[] bucket) {
    for (int i = 1; i < bucket.length; i++) {
        immutable value = bucket[i];
        int j = i - 1;
        while (j >= 0 && value < bucket[j]) {
            bucket[j + 1] = bucket[j];
            j--;
        }
        bucket[j + 1] = value;
    }
}

double[] bucketSort(const double[] input) {
    // Find the maximum value; it and the length of the list decide which value goes into which bucket
    immutable n = input.length;
    immutable size = input.maxElement / n;

    // Create n empty buckets
    auto buckets = new double[][n];

    // Put the values into the buckets based on the size
    foreach (x; input) {
        immutable j = cast(size_t)(x / size);
        buckets[j != n ? j : n - 1] ~= x;
    }

    // Sort the values within each bucket
    foreach (bucket; buckets) insertionSort(bucket);

    // Join the sorted buckets into a single list
    double[] output;
    foreach (bucket; buckets) output ~= bucket;
    return output;
}

void show(const double[] numbers) {
    writefln("[%(%.2f, %)]", numbers);
}

void main() {
    // The numbers must be 0 or more, with at least one above 0
    const double[][] lists = [[1.20, 0.22, 0.43, 0.36, 0.39, 0.27], [29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7]];
    foreach (input; lists) {
        writeln("ORIGINAL LIST:");
        show(input);
        writeln("SORTED LIST:");
        show(bucketSort(input));
    }
}
