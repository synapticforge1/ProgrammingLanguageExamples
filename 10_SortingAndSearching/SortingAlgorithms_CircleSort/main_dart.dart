// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Circle sort on the half-open range [lo, hi); returns the number of swaps.
int circleSortInner(List<int> a, int lo, int hi) {
  final n = hi - lo;
  if (n < 2) return 0;
  var swaps = 0;
  final m = n ~/ 2;
  for (var i = 0; i < m; i++) {
    if (a[hi - (i + 1)] < a[lo + i]) {
      final t = a[hi - (i + 1)];
      a[hi - (i + 1)] = a[lo + i];
      a[lo + i] = t;
      swaps++;
    }
  }
  if ((n & 1) == 1 && a[lo + m] < a[lo + m - 1]) {
    final t = a[lo + m];
    a[lo + m] = a[lo + m - 1];
    a[lo + m - 1] = t;
    swaps++;
  }
  return swaps + circleSortInner(a, lo, lo + m) + circleSortInner(a, lo + m, hi);
}

void sortArray(List<int> a) {
  while (circleSortInner(a, 0, a.length) != 0) {}
}

void main() {
  final a = [5, -1, 101, -4, 0, 1, 8, 6, 2, 3];
  print(a.join(' '));
  sortArray(a);
  print(a.join(' '));
}
