// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void sortArray(List<int> a) {
  var lo = a[0], hi = a[0];
  for (final v in a) {
    if (v < lo) lo = v;
    if (v > hi) hi = v;
  }
  final count = List<int>.filled(hi - lo + 1, 0);
  for (final v in a) {
    count[v - lo]++;
  }
  var z = 0;
  for (var v = lo; v <= hi; v++) {
    for (var j = 0; j < count[v - lo]; j++) {
      a[z++] = v;
    }
  }
}

void main() {
  final a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
  print(a.join(' '));
  sortArray(a);
  print(a.join(' '));
}
