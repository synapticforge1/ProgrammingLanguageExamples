// Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void stooge_sort_range(int[] a, int i, int j) {
  if (a[j] < a[i]) { int x = a[i]; a[i] = a[j]; a[j] = x; }
  if (j - i > 1) {
    int t = (j - i + 1) / 3;
    stooge_sort_range(a, i, j - t);
    stooge_sort_range(a, i + t, j);
    stooge_sort_range(a, i, j - t);
  }
}

void stooge_sort(int[] a) {
  stooge_sort_range(a, 0, a.length - 1);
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
  stooge_sort(a);
  print_all(a);
}
