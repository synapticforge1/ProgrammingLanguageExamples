// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void sort_array(int[] a) {
    int n = a.length;
    int gap = n;
    bool swapped = true;
    while (gap > 1 || swapped) {
        gap = gap * 10 / 13;
        if (gap == 9 || gap == 10) gap = 11;
        if (gap < 1) gap = 1;
        swapped = false;
        for (int i = 0, j = gap; j < n; i++, j++) {
            if (a[i] > a[j]) {
                int t = a[i]; a[i] = a[j]; a[j] = t;
                swapped = true;
            }
        }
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
    int[] a = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
    print("%s\n", show(a));
    sort_array(a);
    print("%s\n", show(a));
}
