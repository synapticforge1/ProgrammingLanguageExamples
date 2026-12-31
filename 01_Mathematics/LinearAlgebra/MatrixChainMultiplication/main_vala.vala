// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
string[] aux (int n, int k) {
    string[] r = {};
    if (n == 1) {
r += "%d".printf (k);
    } else if (n == 2) {
r += "[%d, %d]".printf (k, k + 1);
    } else {
for (int i = 1; i < n; i++) {
    foreach (unowned string u in aux (i, k)) {
        foreach (unowned string v in aux (n - i, k + i)) {
            r += "[%s, %s]".printf (u, v);
        }
    }
}
    }
    return r;
}

string order (int[,] s, int i, int j) {
    if (i == j) {
return ((char) (i + 65)).to_string ();
    }
    int k = s[i, j];
    return "(" + order (s, i, k) + order (s, k + 1, j) + ")";
}

void run (int[] dims) {
    int n = dims.length - 1;
    int[,] m = new int[n, n];
    int[,] s = new int[n, n];
    for (int len = 1; len < n; len++) {
        for (int i = 0; i < n - len; i++) {
            int j = i + len;
            m[i, j] = int.MAX;
            for (int k = i; k < j; k++) {
                int cost = m[i, k] + m[k + 1, j] + dims[i] * dims[k + 1] * dims[j + 1];
                if (cost < m[i, j]) {
                    m[i, j] = cost;
                    s[i, j] = k;
                }
            }
        }
}
var sb = new StringBuilder ();
for (int x = 0; x < dims.length; x++) {
    if (x > 0) sb.append (", ");
    sb.append ("%d".printf (dims[x]));
}
print ("Dims  : [%s]\n", sb.str);
print ("Order : %s\n", order (s, 0, n - 1));
print ("Cost  : %d\n\n", m[0, n - 1]);
}

void main () {
    foreach (unowned string u in aux (4, 0)) {
    print ("%s\n", u);
    }
    print ("\n");
    run ({ 5, 6, 3, 1 });
    run ({ 1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2 });
    run ({ 1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10 });
}
