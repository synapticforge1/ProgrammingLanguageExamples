// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string[] data(string dw01_extra) {
    return {
        "des_system_lib std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee",
        "dw01 ieee dw01 dware gtech " + dw01_extra,
        "dw02 ieee dw02 dware",
        "dw03 std synopsys dware dw03 dw02 dw01 ieee gtech",
        "dw04 dw04 ieee dw01 dware gtech",
        "dw05 dw05 ieee dware",
        "dw06 dw06 ieee dware",
        "dw07 ieee dware",
        "dware ieee dware",
        "gtech ieee gtech",
        "ramlib std ieee",
        "std_cell_lib ieee std_cell_lib",
        "synopsys"
    };
}

int node_index(string[] names, int n, string s) {
    for (int i = 0; i < n; i++)
        if (names[i] == s) return i;
    return -1;
}

// Kahn's algorithm, one dependency level at a time (each level sorted alphabetically).
// Returns the printable levels, or an empty array when the dependencies cannot be ordered.
string[] levels(string[] lines) {
    string[] names = new string[64];
    bool[,] dep = new bool[64, 64];
    int n = 0;
    foreach (string line in lines) {
        string[] parts = line.split(" ");
        int lib = -1;
        bool first = true;
        foreach (string tok in parts) {
            if (tok == "") continue;
            int i = node_index(names, n, tok);
            if (i < 0) { names[n] = tok; i = n++; }
            if (first) { lib = i; first = false; }
            else if (i != lib) dep[lib, i] = true;  // ignore self dependencies
        }
    }
    bool[] done = new bool[64];
    int ndone = 0;
    string[] result = {};
    while (ndone < n) {
        string[] ready = {};
        for (int i = 0; i < n; i++) {
            if (done[i]) continue;
            bool ok = true;
            for (int j = 0; j < n; j++)
                if (dep[i, j] && !done[j]) ok = false;
            if (ok) ready += names[i];
        }
        if (ready.length == 0) return {};
        // insertion sort, byte order
        for (int i = 1; i < ready.length; i++) {
            string key = ready[i];
            int j = i - 1;
            while (j >= 0 && strcmp(ready[j], key) > 0) { ready[j + 1] = ready[j]; j--; }
            ready[j + 1] = key;
        }
        foreach (string r in ready) {
            done[node_index(names, n, r)] = true;
            ndone++;
        }
        result += string.joinv(" ", ready);
    }
    return result;
}

void main() {
    print("Compile order, one dependency level per line:\n");
    string[] lv = levels(data(""));
    for (int i = 0; i < lv.length; i++)
        print("%d: %s\n", i + 1, lv[i]);
    print("\nWith dw04 added to the dependencies of dw01:\n");
    print("%s\n", levels(data("dw04")).length > 0 ? "orderable" : "unorderable: dependency cycle detected");
}
