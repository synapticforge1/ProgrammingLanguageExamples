// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and the output format of main_py.py. See ATTRIBUTION.md.
import std.stdio, std.math, std.numeric;

T[][] cholesky(T)(in T[][] A) pure nothrow /*@safe*/ {
    auto L = new T[][](A.length, A.length);
    foreach (immutable r, row; L)
        row[r + 1 .. $] = 0;
    foreach (immutable i; 0 .. A.length)
        foreach (immutable j; 0 .. i + 1) {
            auto t = dotProduct(L[i][0 .. j], L[j][0 .. j]);
            L[i][j] = (i == j) ? (A[i][i] - t) ^^ 0.5 :
                                 (1.0 / L[j][j] * (A[i][j] - t));
        }
    return L;
}

void main() {
    immutable double[][] m1 = [[25, 15, -5],
                               [15, 18,  0],
                               [-5,  0, 11]];
    writeln("Test 1: ");
    writefln("%(%(%9.5f%|, %)\n%)", m1);
    writeln();
    writeln("Lower Cholesky 1: ");
    writefln("%(%(%9.5f%|, %)\n%)", m1.cholesky);
    writeln();

    immutable double[][] m2 = [[18, 22,  54,  42],
                               [22, 70,  86,  62],
                               [54, 86, 174, 134],
                               [42, 62, 134, 106]];
    writeln("Test 2: ");
    writefln("%(%(%9.5f%|, %)\n%)", m2);
    writeln();
    writeln("Lower Cholesky 2: ");
    writefln("%(%(%9.5f%|, %)\n%)", m2.cholesky);
}
