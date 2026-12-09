// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void sortArray(List<int> a) {
  var lo = 0, hi = a.length - 1;
  var swapped = true;
  while (swapped) {
    swapped = false;
    for (var i = lo; i < hi; i++) {
      if (a[i] > a[i + 1]) {
        final t = a[i];
        a[i] = a[i + 1];
        a[i + 1] = t;
        swapped = true;
      }
    }
    if (!swapped) break;
    swapped = false;
    hi--;
    for (var i = hi - 1; i >= lo; i--) {
      if (a[i] > a[i + 1]) {
        final t = a[i];
        a[i] = a[i + 1];
        a[i + 1] = t;
        swapped = true;
      }
    }
    lo++;
  }
}

void main() {
  final a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
  print(a.join(' '));
  sortArray(a);
  print(a.join(' '));
}
