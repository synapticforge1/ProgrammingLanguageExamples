// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Written for this collection from the task description (Rosetta Code has no Vala solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
// merge sorted x and y into out; returns the merged length
int strand_sort_range(int[] x, int nx, int[] y, int ny, int[] o) {
  int i = 0, j = 0, k = 0;
  while (i < nx && j < ny) o[k++] = x[i] <= y[j] ? x[i++] : y[j++];
  while (i < nx) o[k++] = x[i++];
  while (j < ny) o[k++] = y[j++];
  return k;
}

// repeatedly pull an ascending strand out of the input and merge it into the result
void strand_sort(int[] a) {
  int n = a.length;
  int[] rem = new int[n], keep = new int[n], sub = new int[n], res = new int[n], tmp = new int[n];
  int nrem = n, nres = 0;
  for (int i = 0; i < n; i++) rem[i] = a[i];
  while (nrem > 0) {
    int ns = 1, nk = 0;
    sub[0] = rem[0];
    for (int i = 1; i < nrem; i++) {
      if (rem[i] >= sub[ns - 1]) sub[ns++] = rem[i];
      else keep[nk++] = rem[i];
    }
    for (int i = 0; i < nk; i++) rem[i] = keep[i];
    nrem = nk;
    nres = strand_sort_range(res, nres, sub, ns, tmp);
    for (int i = 0; i < nres; i++) res[i] = tmp[i];
  }
  for (int i = 0; i < n; i++) a[i] = res[i];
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
  strand_sort(a);
  print_all(a);
}
