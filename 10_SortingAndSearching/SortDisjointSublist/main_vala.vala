// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    int[] values = { 7, 6, 5, 4, 3, 2, 1, 0 };
    int[] idx = { 6, 1, 7 };

    // sort indices, then the values found at those indices
    int[] sorted_idx = idx;
    for (int i = 0; i < sorted_idx.length; i++)
        for (int j = i + 1; j < sorted_idx.length; j++)
            if (sorted_idx[j] < sorted_idx[i]) {
                int t = sorted_idx[i]; sorted_idx[i] = sorted_idx[j]; sorted_idx[j] = t;
            }
    int[] sub = new int[sorted_idx.length];
    for (int k = 0; k < sorted_idx.length; k++)
        sub[k] = values[sorted_idx[k]];
    for (int i = 0; i < sub.length; i++)
        for (int j = i + 1; j < sub.length; j++)
            if (sub[j] < sub[i]) {
                int t = sub[i]; sub[i] = sub[j]; sub[j] = t;
            }
    for (int k = 0; k < sorted_idx.length; k++)
        values[sorted_idx[k]] = sub[k];

    var sb = new StringBuilder("[");
    for (int i = 0; i < values.length; i++) {
        if (i > 0) sb.append(", ");
        sb.append(values[i].to_string());
    }
    sb.append("]");
    print("%s\n", sb.str);
}
