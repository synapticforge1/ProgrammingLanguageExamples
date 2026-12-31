// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio, std.format, std.conv;

// All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
string[] aux(int n, int k) {
    string[] r;
    if (n == 1) {
        r ~= k.to!string;
    } else if (n == 2) {
        r ~= format("[%d, %d]", k, k + 1);
    } else {
        foreach (i; 1 .. n) {
            foreach (u; aux(i, k)) {
                foreach (v; aux(n - i, k + i)) {
                    r ~= "[" ~ u ~ ", " ~ v ~ "]";
                }
            }
        }
    }
    return r;
}

string order(const int[][] s, int i, int j) {
    if (i == j) return [cast(char)(i + 65)].idup;
    return "(" ~ order(s, i, s[i][j]) ~ order(s, s[i][j] + 1, j) ~ ")";
}

void run(const int[] dims) {
    immutable n = cast(int)dims.length - 1;
    auto m = new int[][](n, n);
    auto s = new int[][](n, n);
    foreach (len; 1 .. n) {
        foreach (i; 0 .. n - len) {
            immutable j = i + len;
            m[i][j] = int.max;
            foreach (k; i .. j) {
                immutable cost = m[i][k] + m[k + 1][j] + dims[i] * dims[k + 1] * dims[j + 1];
                if (cost < m[i][j]) {
                    m[i][j] = cost;
                    s[i][j] = k;
                }
            }
        }
    }
    writeln("Dims  : ", dims);
    writeln("Order : ", order(s, 0, n - 1));
    writeln("Cost  : ", m[0][n - 1]);
    writeln();
}

void main() {
    foreach (u; aux(4, 0)) writeln(u);
    writeln();
    run([5, 6, 3, 1]);
    run([1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2]);
    run([1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10]);
}
