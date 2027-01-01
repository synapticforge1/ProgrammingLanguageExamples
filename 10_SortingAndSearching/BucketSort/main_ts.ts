// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
function insertionSort(bucket: number[]): void {
    for (let i = 1; i < bucket.length; i++) {
        const value = bucket[i];
        let j = i - 1;
        while (j >= 0 && value < bucket[j]) {
            bucket[j + 1] = bucket[j];
            j--;
        }
        bucket[j + 1] = value;
    }
}

function bucketSort(input: number[]): number[] {
    // Find the maximum value; it and the length of the list decide which value goes into which bucket
    const n = input.length;
    const size = Math.max(...input) / n;

    // Create n empty buckets
    const buckets: number[][] = Array.from({ length: n }, () => []);

    // Put the values into the buckets based on the size
    for (const x of input) {
        const j = Math.trunc(x / size);
        buckets[j !== n ? j : n - 1].push(x);
    }

    // Sort the values within each bucket
    buckets.forEach(insertionSort);

    // Join the sorted buckets into a single list
    return buckets.flat();
}

function text(numbers: number[]): string {
    return `[${numbers.map((x) => x.toFixed(2)).join(", ")}]`;
}

// The numbers must be 0 or more, with at least one above 0
for (const input of [[1.20, 0.22, 0.43, 0.36, 0.39, 0.27], [29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7]]) {
    console.log("ORIGINAL LIST:");
    console.log(text(input));
    console.log("SORTED LIST:");
    console.log(text(bucketSort(input)));
}
