// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void bead_sort(int[] a) {
    int n = a.length;
    int mx = a[0];
    foreach (int v in a) {
        if (v > mx) mx = v;
    }
    uint8[] beads = new uint8[n * mx];
    for (int i = 0; i < n; i++)
        for (int j = 0; j < a[i]; j++) beads[i * mx + j] = 1;
    for (int j = 0; j < mx; j++) {
        int sum = 0;
        for (int i = 0; i < n; i++) {
            sum += beads[i * mx + j];
            beads[i * mx + j] = 0;
        }
        for (int i = n - sum; i < n; i++) beads[i * mx + j] = 1;
    }
    for (int i = 0; i < n; i++) {
        int j = 0;
        while (j < mx && beads[i * mx + j] == 1) j++;
        a[i] = j;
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
    int[] x = {5, 3, 1, 7, 4, 1, 1, 20};
    print("%s\n", show(x));
    bead_sort(x);
    print("%s\n", show(x));
}
