// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void stoogeSortRange(List<int> a, int i, int j) {
  if (a[j] < a[i]) {
    final x = a[i];
    a[i] = a[j];
    a[j] = x;
  }
  if (j - i > 1) {
    final t = (j - i + 1) ~/ 3;
    stoogeSortRange(a, i, j - t);
    stoogeSortRange(a, i + t, j);
    stoogeSortRange(a, i, j - t);
  }
}

void stoogeSort(List<int> a) => stoogeSortRange(a, 0, a.length - 1);

void main() {
  final a = <int>[4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
  print(a.join(' '));
  stoogeSort(a);
  print(a.join(' '));
}
