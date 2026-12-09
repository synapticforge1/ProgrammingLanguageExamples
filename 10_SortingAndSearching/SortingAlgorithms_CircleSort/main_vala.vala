// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Circle sort on the half-open range [lo, hi); returns the number of swaps.
int circle_sort_inner(int[] a, int lo, int hi) {
    int n = hi - lo;
    if (n < 2) return 0;
    int swaps = 0;
    int m = n / 2;
    for (int i = 0; i < m; i++) {
        if (a[hi - (i + 1)] < a[lo + i]) {
            int t = a[hi - (i + 1)]; a[hi - (i + 1)] = a[lo + i]; a[lo + i] = t;
            swaps++;
        }
    }
    if ((n & 1) == 1 && a[lo + m] < a[lo + m - 1]) {
        int t = a[lo + m]; a[lo + m] = a[lo + m - 1]; a[lo + m - 1] = t;
        swaps++;
    }
    return swaps + circle_sort_inner(a, lo, lo + m) + circle_sort_inner(a, lo + m, hi);
}

void sort_array(int[] a) {
    while (circle_sort_inner(a, 0, a.length) != 0) {}
}

string show(int[] a) {
    var sb = new StringBuilder();
    for (int i = 0; i < a.length; i++) {
        if (i > 0) sb.append(" ");
        sb.append(a[i].to_string());
    }
    return sb.str;
}

void main() {
    int[] a = {5, -1, 101, -4, 0, 1, 8, 6, 2, 3};
    print("%s\n", show(a));
    sort_array(a);
    print("%s\n", show(a));
}
