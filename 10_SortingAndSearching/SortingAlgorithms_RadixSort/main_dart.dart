// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Written for this collection from the task description (Rosetta Code has no Dart solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
// LSD radix sort (base 10); values are offset by the minimum so negatives work.
void radixSort(List<int> a) {
  final mn = a.reduce((x, y) => x < y ? x : y);
  final mx = a.reduce((x, y) => x > y ? x : y);
  final b = List<int>.filled(a.length, 0);
  for (var e = 1; (mx - mn) ~/ e > 0; e *= 10) {
    final cnt = List<int>.filled(10, 0);
    for (final x in a) {
      cnt[((x - mn) ~/ e) % 10]++;
    }
    for (var d = 1; d < 10; d++) {
      cnt[d] += cnt[d - 1];
    }
    for (var i = a.length - 1; i >= 0; i--) {
      b[--cnt[((a[i] - mn) ~/ e) % 10]] = a[i];
    }
    for (var i = 0; i < a.length; i++) {
      a[i] = b[i];
    }
  }
}

void main() {
  final a = <int>[4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
  print(a.join(' '));
  radixSort(a);
  print(a.join(' '));
}
