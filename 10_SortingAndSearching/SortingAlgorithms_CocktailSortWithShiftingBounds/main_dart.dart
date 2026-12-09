// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void sortArray(List<int> a) {
  var b = 0, e = a.length - 1;
  while (b <= e) {
    var nb = e, ne = b;
    for (var i = b; i < e; i++) {
      if (a[i] > a[i + 1]) {
        final t = a[i];
        a[i] = a[i + 1];
        a[i + 1] = t;
        ne = i;
      }
    }
    e = ne;
    for (var i = e - 1; i >= b; i--) {
      if (a[i] > a[i + 1]) {
        final t = a[i];
        a[i] = a[i + 1];
        a[i + 1] = t;
        nb = i;
      }
    }
    b = nb + 1;
  }
}

void main() {
  final a = [7, 6, 5, 9, 8, 4, 3, 1, 2, 0];
  print(a.join(' '));
  sortArray(a);
  print(a.join(' '));
}
