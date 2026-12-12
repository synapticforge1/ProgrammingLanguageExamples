// Rosetta Code: Verhoeff algorithm - https://rosettacode.org/wiki/Verhoeff_algorithm
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;

immutable int[10][10] d = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9], [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
    [2, 3, 4, 0, 1, 7, 8, 9, 5, 6], [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
    [4, 0, 1, 2, 3, 9, 5, 6, 7, 8], [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
    [6, 5, 9, 8, 7, 1, 0, 4, 3, 2], [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
    [8, 7, 6, 5, 9, 3, 2, 1, 0, 4], [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
];

immutable int[10] inv = [0, 4, 3, 2, 1, 5, 6, 7, 8, 9];

immutable int[10][8] p = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9], [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
    [5, 8, 0, 3, 7, 9, 6, 1, 4, 2], [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
    [9, 4, 5, 3, 1, 2, 6, 8, 7, 0], [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
    [2, 7, 9, 3, 8, 0, 6, 4, 1, 5], [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
];

int verhoeff(string s, bool validate, bool verbose) {
    if (verbose) {
        string t = validate ? "Validation" : "Check digit";
        writefln("\n%s calculations for %s:\n", t, s);
        writeln(" i  ni  p[i,ni]   c");
        writeln("------------------");
    }
    int len = cast(int) s.length;
    if (validate)
        --len;
    int c = 0;
    for (int i = len; i >= 0; --i) {
        int ni = (i == len && !validate) ? 0 : s[i] - '0';
        assert(ni >= 0 && ni < 10);
        int pi = p[(len - i) % 8][ni];
        c = d[c][pi];
        if (verbose)
            writefln("%2d  %d      %d    %d", len - i, ni, pi, c);
    }
    if (verbose && !validate)
        writefln("\ninv(%d) = %d", c, inv[c]);
    return validate ? (c == 0) : inv[c];
}

void main() {
    string[3] ss = ["236", "12345", "123456789012"];
    foreach (i, s; ss) {
        bool verbose = i < 2;
        int c = verhoeff(s, false, verbose);
        writefln("\nThe check digit for '%s' is %d.", s, c);
        foreach (j; 0 .. 2) {
            string sc = s ~ cast(char)(j == 0 ? c + '0' : '9');
            int v = verhoeff(sc, true, verbose);
            writefln("\nThe validation for '%s' is %s.", sc, v ? "correct" : "incorrect");
        }
    }
}
