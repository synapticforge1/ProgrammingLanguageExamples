// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Written for this collection from the task description (Rosetta Code has no Vala solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
// LSD radix sort (base 10); values are offset by the minimum so negatives work.
void radix_sort(int[] a) {
  int mn = a[0], mx = a[0];
  foreach (int x in a) {
    if (x < mn) mn = x;
    if (x > mx) mx = x;
  }
  int[] b = new int[a.length];
  for (long e = 1; ((long) mx - mn) / e > 0; e *= 10) {
    int[] cnt = new int[10];
    foreach (int x in a) cnt[(int) (((x - mn) / e) % 10)]++;
    for (int d = 1; d < 10; d++) cnt[d] += cnt[d - 1];
    for (int i = a.length - 1; i >= 0; i--) {
      int d = (int) (((a[i] - mn) / e) % 10);
      cnt[d]--;
      b[cnt[d]] = a[i];
    }
    for (int i = 0; i < a.length; i++) a[i] = b[i];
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
  radix_sort(a);
  print_all(a);
}
