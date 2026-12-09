// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Deterministic LCG shared by every language version of this example.
uint64 state = 12345;

int rnd() {
    state = (state * 1664525 + 1013904223) % 4294967296;
    return (int) (state >> 16);
}

bool is_sorted(int[] a) {
    for (int i = 1; i < a.length; i++) {
        if (a[i] < a[i - 1]) return false;
    }
    return true;
}

void shuffle(int[] a) {
    for (int i = a.length - 1; i >= 1; i--) {
        int j = rnd() % (i + 1);
        int t = a[i];
        a[i] = a[j];
        a[j] = t;
    }
}

int bogosort(int[] a) {
    int count = 0;
    while (!is_sorted(a)) {
        shuffle(a);
        count++;
    }
    return count;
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
    int[] a = {4, 2, 5, 1, 3, 2};
    print("%s\n", show(a));
    bogosort(a);
    print("%s\n", show(a));
}
