// Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void shell_sort(int[] a) {
  for (int h = a.length / 2; h > 0; h /= 2) {
    for (int i = h; i < a.length; i++) {
      int t = a[i], j = i;
      for (; j >= h && a[j - h] > t; j -= h) a[j] = a[j - h];
      a[j] = t;
    }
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
  shell_sort(a);
  print_all(a);
}
