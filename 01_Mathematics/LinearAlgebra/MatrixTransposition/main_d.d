// Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (the 3x3 matrix and the output format of main_py.py). See ATTRIBUTION.md.
T[][] transpose(T)(in T[][] m) pure nothrow {
    auto r = new typeof(return)(m[0].length, m.length);
    foreach (immutable nr, const row; m)
        foreach (immutable nc, immutable c; row)
            r[nc][nr] = c;
    return r;
}

void printMatrix(string label, const int[][] m) {
    import std.stdio;
    writeln(label, ":");
    foreach (row; m)
        writeln("  ", row);
    writeln();
}

void main() {
    immutable M = [[1, 2, 3],
                   [4, 5, 6],
                   [7, 8, 9]];
    printMatrix("Original", M);
    printMatrix("Transposed", M.transpose);
}
