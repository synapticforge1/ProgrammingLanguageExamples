// Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void flip(int[] a, int k) {
    int lo = 0;
    int hi = k;
    while (lo < hi) {
        {
            int swap_t = a[lo];
            a[lo] = a[hi];
            a[hi] = swap_t;
        }
        lo = lo + 1;
        hi = hi - 1;
    }
}

void pancake_sort(int[] a, int n) {
    int top = n;
    while (top > 1) {
        int mx = 0;
        int i = 1;
        while (i < top) {
            if (a[i] > a[mx]) {
                mx = i;
            }
            i = i + 1;
        }
        if (mx != (top - 1)) {
            if (mx > 0) {
                flip(a, mx);
            }
            flip(a, top - 1);
        }
        top = top - 1;
    }
}

void show(int[] a) {
    var sb = new StringBuilder();
    for (int i = 0; i < a.length; i++)
        sb.append_printf("%s%d", i == 0 ? "" : " ", a[i]);
    print("%s\n", sb.str);
}

void main() {
    int[] a = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
    int n = a.length;
    show(a);
    pancake_sort(a, n);
    show(a);
}
