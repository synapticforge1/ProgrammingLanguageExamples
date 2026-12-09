// Rosetta Code: Sorting algorithms/Bubble sort - https://rosettacode.org/wiki/Sorting_algorithms/Bubble_sort
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void bubbleSort(List<int> a) {
  var n = a.length;
  var swapped = true;
  while (swapped) {
    swapped = false;
    for (var i = 1; i < n; i++) {
      if (a[i] < a[i - 1]) {
        final t = a[i];
        a[i] = a[i - 1];
        a[i - 1] = t;
        swapped = true;
      }
    }
    n--;
  }
}

void main() {
  final a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
  print(a.join(' '));
  bubbleSort(a);
  print(a.join(' '));
}
