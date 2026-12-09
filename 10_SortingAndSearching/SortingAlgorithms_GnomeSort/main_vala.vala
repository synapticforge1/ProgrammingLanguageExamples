// Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void gnome_sort(int[] a, int n) {
    int i = 1;
    int j = 2;
    while (i < n) {
        if (a[i - 1] <= a[i]) {
            i = j;
            j = j + 1;
        } else {
            {
                int swap_t = a[i - 1];
                a[i - 1] = a[i];
                a[i] = swap_t;
            }
            i = i - 1;
            if (i == 0) {
                i = j;
                j = j + 1;
            }
        }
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
    gnome_sort(a, n);
    show(a);
}
