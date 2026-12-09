// Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int[] lex_order(int n) {
    int first = n < 1 ? n : 1;
    int last = n < 1 ? 1 : n;
    string[] strs = {};
    for (int i = first; i <= last; i++)
        strs += i.to_string();
    // sort by byte order
    for (int i = 1; i < strs.length; i++) {
        string key = strs[i];
        int j = i - 1;
        while (j >= 0 && strcmp(strs[j], key) > 0) {
            strs[j + 1] = strs[j];
            j--;
        }
        strs[j + 1] = key;
    }
    int[] ints = {};
    foreach (string s in strs)
        ints += int.parse(s);
    return ints;
}

void main() {
    print("In lexicographical order:\n\n");
    int[] numbers = { 0, 5, 13, 21, -22 };
    foreach (int n in numbers) {
        var sb = new StringBuilder();
        int[] v = lex_order(n);
        for (int i = 0; i < v.length; i++) {
            if (i > 0) sb.append(", ");
            sb.append(v[i].to_string());
        }
        print("%3d: [%s]\n", n, sb.str);
    }
}
