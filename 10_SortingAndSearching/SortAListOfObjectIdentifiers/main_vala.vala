// Rosetta Code: Sort a list of object identifiers - https://rosettacode.org/wiki/Sort_a_list_of_object_identifiers
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int[] parse(string s) {
    string[] parts = s.split(".");
    int[] v = new int[parts.length];
    for (int i = 0; i < parts.length; i++)
        v[i] = int.parse(parts[i]);
    return v;
}

int compare_oid(string a, string b) {
    int[] x = parse(a);
    int[] y = parse(b);
    int n = int.min(x.length, y.length);
    for (int i = 0; i < n; i++) {
        if (x[i] != y[i])
            return x[i] < y[i] ? -1 : 1;
    }
    return x.length - y.length;
}

void main() {
    string[] oids = {
        "1.3.6.1.4.1.11.2.17.19.3.4.0.10",
        "1.3.6.1.4.1.11.2.17.5.2.0.79",
        "1.3.6.1.4.1.11.2.17.19.3.4.0.4",
        "1.3.6.1.4.1.11150.3.4.0.1",
        "1.3.6.1.4.1.11.2.17.19.3.4.0.1",
        "1.3.6.1.4.1.11150.3.4.0"
    };
    // insertion sort (no libgee available)
    for (int i = 1; i < oids.length; i++) {
        string key = oids[i];
        int j = i - 1;
        while (j >= 0 && compare_oid(oids[j], key) > 0) {
            oids[j + 1] = oids[j];
            j--;
        }
        oids[j + 1] = key;
    }
    foreach (var s in oids)
        print("%s\n", s);
}
