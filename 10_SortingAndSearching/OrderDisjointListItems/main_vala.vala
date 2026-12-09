// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string[] toks(string s) {
    string[] r = {};
    if (s.contains(" ")) {
        foreach (string w in s.split(" ")) {
            if (w != "") r += w;
        }
    } else {
        for (int i = 0; i < s.length; i++) r += s.substring(i, 1);
    }
    return r;
}

string pad(string s, int n) {
    var sb = new StringBuilder(s);
    while (sb.str.length < n) sb.append_c(' ');
    return sb.str;
}

void order_disjoint(string[] data, string[] items) {
    bool[] used = new bool[data.length];
    int[] idx = {};
    foreach (string it in items) {
        for (int j = 0; j < data.length; j++) {
            if (!used[j] && data[j] == it) { used[j] = true; idx += j; break; }
        }
    }
    for (int a = 1; a < idx.length; a++) {
        int v = idx[a];
        int b = a - 1;
        while (b >= 0 && idx[b] > v) { idx[b + 1] = idx[b]; b--; }
        idx[b + 1] = v;
    }
    for (int i = 0; i < idx.length; i++) data[idx[i]] = items[i];
}

void main() {
    string[] ds = {"the cat sat on the mat", "the cat sat on the mat", "ABCABCABC", "ABCABDABE", "AB", "AB", "ABBA",
                   "", "A", "AB", "ABBA", "ABAB", "ABAB", "ABCCBA", "ABCCBA"};
    string[] its = {"mat cat", "cat mat", "CACA", "EADA", "B", "BA", "BA",
                    "", "A", "", "AB", "AB", "BABA", "ACAC", "CACA"};
    for (int c = 0; c < ds.length; c++) {
        string[] d = toks(ds[c]);
        string[] it = toks(its[c]);
        string a = pad("'" + string.joinv(" ", d) + "'", 24);
        string b = pad("'" + string.joinv(" ", it) + "'", 9);
        order_disjoint(d, it);
        print("Data M: %s Order N: %s -> M' '%s'\n", a, b, string.joinv(" ", d));
    }
}
