// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
bool in_order(int[] a, int n) {
    int i = 1;
    while (i < n) {
        if (a[i - 1] > a[i]) {
            return false;
        }
        i = i + 1;
    }
    return true;
}

void next_permutation(int[] a, int n) {
    int i = n - 2;
    while ((i >= 0) && (a[i] >= a[i + 1])) {
        i = i - 1;
    }
    if (i < 0) {
        int lo = 0;
        int hi = n - 1;
        while (lo < hi) {
            {
                int swap_t = a[lo];
                a[lo] = a[hi];
                a[hi] = swap_t;
            }
            lo = lo + 1;
            hi = hi - 1;
        }
        return;
    }
    int j = n - 1;
    while (a[j] <= a[i]) {
        j = j - 1;
    }
    {
        int swap_t = a[i];
        a[i] = a[j];
        a[j] = swap_t;
    }
    int lo2 = i + 1;
    int hi2 = n - 1;
    while (lo2 < hi2) {
        {
            int swap_t = a[lo2];
            a[lo2] = a[hi2];
            a[hi2] = swap_t;
        }
        lo2 = lo2 + 1;
        hi2 = hi2 - 1;
    }
}

void permutation_sort(int[] a, int n) {
    while (!in_order(a, n)) {
        next_permutation(a, n);
    }
}

void show(int[] a) {
    var sb = new StringBuilder();
    for (int i = 0; i < a.length; i++)
        sb.append_printf("%s%d", i == 0 ? "" : " ", a[i]);
    print("%s\n", sb.str);
}

void main() {
    int[] a = {4, 65, 2, -31, 0, 99, 2, 83};
    int n = a.length;
    show(a);
    permutation_sort(a, n);
    show(a);
}
