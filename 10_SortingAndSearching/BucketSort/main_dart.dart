// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
import 'dart:math';

void insertionSort(List<double> bucket) {
  for (var i = 1; i < bucket.length; i++) {
    final value = bucket[i];
    var j = i - 1;
    while (j >= 0 && value < bucket[j]) {
      bucket[j + 1] = bucket[j];
      j--;
    }
    bucket[j + 1] = value;
  }
}

List<double> bucketSort(List<double> input) {
  // Find the maximum value; it and the length of the list decide which value goes into which bucket
  final n = input.length;
  final size = input.reduce(max) / n;

  // Create n empty buckets
  final buckets = List.generate(n, (_) => <double>[]);

  // Put the values into the buckets based on the size
  for (final x in input) {
    final j = (x / size).truncate();
    buckets[j != n ? j : n - 1].add(x);
  }

  // Sort the values within each bucket
  buckets.forEach(insertionSort);

  // Join the sorted buckets into a single list
  return [for (final bucket in buckets) ...bucket];
}

String text(List<double> numbers) => '[${numbers.map((x) => x.toStringAsFixed(2)).join(', ')}]';

void main() {
  // The numbers must be 0 or more, with at least one above 0
  const lists = <List<double>>[
    [1.20, 0.22, 0.43, 0.36, 0.39, 0.27],
    [29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7],
  ];
  for (final input in lists) {
    print('ORIGINAL LIST:');
    print(text(input));
    print('SORTED LIST:');
    print(text(bucketSort(input)));
  }
}
