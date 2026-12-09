// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void quick_sort_range(int[] a, int lo, int hi) {
  int pivot = a[lo + (hi - lo) / 2], i = lo, j = hi;
  while (i <= j) {
    while (a[i] < pivot) i++;
    while (a[j] > pivot) j--;
    if (i <= j) { int t = a[i]; a[i] = a[j]; a[j] = t; i++; j--; }
  }
  if (lo < j) quick_sort_range(a, lo, j);
  if (i < hi) quick_sort_range(a, i, hi);
}

void quick_sort(int[] a) {
  if (a.length > 1) quick_sort_range(a, 0, a.length - 1);
}

void print_all(int[] array) {
  var sb = new StringBuilder();
  for (int i = 0; i < array.length; i++)
    sb.append_printf("%s%d", i == 0 ? "" : " ", array[i]);
  print("%s\n", sb.str);
}

void main() {
  int[] a = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
  print_all(a);
  quick_sort(a);
  print_all(a);
}
