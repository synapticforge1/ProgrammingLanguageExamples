// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void sort_array(int[] a) {
    int lo = a[0], hi = a[0];
    foreach (int v in a) {
        if (v < lo) lo = v;
        if (v > hi) hi = v;
    }
    int[] count = new int[hi - lo + 1];
    foreach (int v in a) count[v - lo]++;
    int z = 0;
    for (int v = lo; v <= hi; v++)
        for (int j = 0; j < count[v - lo]; j++) a[z++] = v;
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
