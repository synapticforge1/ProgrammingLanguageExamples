// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int bsearch_i(int[] a, int x) {
    int i = 0, j = a.length - 1;
    while (i <= j) {
        int k = i + ((j - i) / 2);
        if (a[k] == x) return k;
        else if (a[k] < x) i = k + 1;
        else j = k - 1;
    }
    return -1;
}

int bsearch_r(int[] a, int x, int i, int j) {
    if (j < i) return -1;
    int k = i + ((j - i) / 2);
    if (a[k] == x) return k;
    else if (a[k] < x) return bsearch_r(a, x, k + 1, j);
    else return bsearch_r(a, x, i, k - 1);
}

void report(int x, int i) {
    if (i >= 0) print("%d is at index %d.\n", x, i);
    else print("%d is not found.\n", x);
}

void main() {
    int[] a = {-31, 0, 1, 2, 2, 4, 65, 83, 99, 782};
    report(2, bsearch_i(a, 2));
    report(782, bsearch_i(a, 782));
    report(5, bsearch_r(a, 5, 0, a.length - 1));
    report(-31, bsearch_r(a, -31, 0, a.length - 1));
}
