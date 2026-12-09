// Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void selection_sort(int[] a) {
  for (int i = 0; i < a.length - 1; i++) {
    int m = i;
    for (int j = i + 1; j < a.length; j++)
      if (a[j] < a[m]) m = j;
    int t = a[i]; a[i] = a[m]; a[m] = t;
  }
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
  selection_sort(a);
  print_all(a);
}
