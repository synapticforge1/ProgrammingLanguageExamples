// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
class Bucket {
    public double[] items = {};
}

void insertion_sort (double[] bucket) {
    for (int i = 1; i < bucket.length; i++) {
        double value = bucket[i];
        int j = i - 1;
        while (j >= 0 && value < bucket[j]) {
            bucket[j + 1] = bucket[j];
            j--;
        }
        bucket[j + 1] = value;
    }
}

double[] bucket_sort (double[] input) {
    // Find the maximum value; it and the length of the list decide which value goes into which bucket
    int n = input.length;
    double max_value = input[0];
    foreach (double x in input) max_value = double.max (max_value, x);
    double size = max_value / n;

    // Create n empty buckets
    var buckets = new Bucket[n];
    for (int x = 0; x < n; x++) buckets[x] = new Bucket ();

    // Put the values into the buckets based on the size
    foreach (double x in input) {
        int j = (int) (x / size);
        buckets[j != n ? j : n - 1].items += x;
    }

    // Sort the values within each bucket
    foreach (var bucket in buckets) insertion_sort (bucket.items);

    // Join the sorted buckets into a single list
    double[] output = {};
    foreach (var bucket in buckets) {
        foreach (double x in bucket.items) output += x;
    }
    return output;
}

string text (double[] numbers) {
    string[] parts = {};
    foreach (double x in numbers) parts += "%.2f".printf (x);
    return "[" + string.joinv (", ", parts) + "]";
}

void run (double[] input) {
    print ("ORIGINAL LIST:\n");
    print ("%s\n", text (input));
    print ("SORTED LIST:\n");
    print ("%s\n", text (bucket_sort (input)));
}

void main () {
    // The numbers must be 0 or more, with at least one above 0
    run ({ 1.20, 0.22, 0.43, 0.36, 0.39, 0.27 });
    run ({ 29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7 });
}
