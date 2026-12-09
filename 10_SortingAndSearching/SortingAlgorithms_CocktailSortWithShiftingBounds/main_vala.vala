// Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void sort_array(int[] a) {
    int b = 0, e = a.length - 1;
    while (b <= e) {
        int nb = e, ne = b;
        for (int i = b; i < e; i++) {
            if (a[i] > a[i + 1]) {
                int t = a[i]; a[i] = a[i + 1]; a[i + 1] = t;
                ne = i;
            }
        }
        e = ne;
        for (int i = e - 1; i >= b; i--) {
            if (a[i] > a[i + 1]) {
                int t = a[i]; a[i] = a[i + 1]; a[i + 1] = t;
                nb = i;
            }
        }
        b = nb + 1;
    }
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
    int[] a = {7, 6, 5, 9, 8, 4, 3, 1, 2, 0};
    print("%s\n", show(a));
    sort_array(a);
    print("%s\n", show(a));
}
