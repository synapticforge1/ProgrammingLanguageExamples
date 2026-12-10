// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Transliterated from main_kt.kt (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
bool next_perm(int[] perm) {
    int size = perm.length;
    int k = -1;
    for (int i = size - 2; i >= 0; i--) {
        if (perm[i] < perm[i + 1]) {
            k = i;
            break;
        }
    }
    if (k == -1) return false;  // last permutation
    for (int l = size - 1; l >= k; l--) {
        if (perm[k] < perm[l]) {
            int temp = perm[k];
            perm[k] = perm[l];
            perm[l] = temp;
            int m = k + 1;
            int n = size - 1;
            while (m < n) {
                int temp2 = perm[m];
                perm[m++] = perm[n];
                perm[n--] = temp2;
            }
            break;
        }
    }
    return true;
}

bool is_monotonic(int[] perm, int from, int size) {
    for (int i = from + 1; i < from + size; i++) {
        if (perm[i] < perm[i - 1]) return false;
    }
    return true;
}

string show(int[] a, int from, int size) {
    var sb = new StringBuilder();
    sb.append("[");
    for (int i = 0; i < size; i++) {
        if (i > 0) sb.append(", ");
        sb.append(a[from + i].to_string());
    }
    sb.append("]");
    return sb.str;
}

void partitions(int[] sizes) {
    print("\npartitions(%s) -> \n\n", show(sizes, 0, sizes.length));
    int total = 0;
    foreach (int s in sizes) total += s;
    int[] perm = new int[total];
    for (int i = 0; i < total; i++) perm[i] = i + 1;

    do {
        var sb = new StringBuilder();
        sb.append("    [");
        int sum = 0;
        bool is_valid = true;
        for (int b = 0; b < sizes.length; b++) {
            if (!is_monotonic(perm, sum, sizes[b])) {
                is_valid = false;
                break;
            }
            if (b > 0) sb.append(", ");
            sb.append(show(perm, sum, sizes[b]));
            sum += sizes[b];
        }
        sb.append("]");
        if (is_valid) print("%s\n", sb.str);
    } while (next_perm(perm));
}

void main() {
    print("Tests of the partitions function:\n");
    partitions({ 2, 0, 2 });
    partitions({ 1, 1, 1 });
}
