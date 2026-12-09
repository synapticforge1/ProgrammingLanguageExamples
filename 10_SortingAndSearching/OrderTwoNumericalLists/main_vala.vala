// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int cmp(int[] a, int[] b) {
    int n = a.length < b.length ? a.length : b.length;
    for (int i = 0; i < n; i++) {
        if (a[i] != b[i]) return a[i] > b[i] ? 1 : -1;
    }
    if (a.length == b.length) return 0;
    return a.length > b.length ? 1 : -1;
}

string show(int[] a) {
    var sb = new StringBuilder("[");
    for (int i = 0; i < a.length; i++) {
        if (i > 0) sb.append(", ");
        sb.append(a[i].to_string());
    }
    sb.append("]");
    return sb.str;
}

int[] get_list(int i) {
    switch (i) {
        case 0: return {1, 2, 3, 4, 5};
        case 1: return {1, 2, 1, 5, 2, 2};
        case 2: return {1, 2, 1, 5, 2};
        case 3: return {1, 2, 1, 5, 2};
        case 4: return {1, 2, 1, 3, 2};
        case 5: return {1, 2, 0, 4, 4, 0, 0, 0};
        default: return {1, 2, 0, 4, 4, 1, 0, 0};
    }
}

void main() {
    const int N = 7;
    for (int i = 0; i < N; i++) {
        print("list%d : %s\n", i + 1, show(get_list(i)));
    }
    print("\n");
    for (int i = 0; i + 1 < N; i++) {
        print("list%d > list%d = %s\n", i + 1, i + 2, cmp(get_list(i), get_list(i + 1)) > 0 ? "True" : "False");
    }
}
