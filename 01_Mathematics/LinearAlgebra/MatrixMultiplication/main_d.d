// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output format (the matrices and the "[%8.2f, ...]" rows of main_py.py; the matrices are double and the RC "body" contract keyword is now "do"). See ATTRIBUTION.md.
import std.stdio, std.string, std.conv, std.numeric,
       std.array, std.algorithm;

bool isRectangular(T)(in T[][] M) pure nothrow {
    return M.all!(row => row.length == M[0].length);
}

T[][] matrixMul(T)(in T[][] A, in T[][] B) pure nothrow
in {
    assert(A.isRectangular && B.isRectangular &&
           !A.empty && !B.empty && A[0].length == B.length);
} do {
    auto result = new T[][](A.length, B[0].length);
    auto aux = new T[B.length];

    foreach (immutable j; 0 .. B[0].length) {
        foreach (immutable k, const row; B)
            aux[k] = row[j];
        foreach (immutable i, const ai; A)
            result[i][j] = dotProduct(ai, aux);
    }

    return result;
}

void main() {
    immutable a = [[-1.0, 1.0, 4.0], [6.0, -4.0, 2.0], [-3.0, 5.0, 0.0], [3.0, 7.0, -2.0]];
    immutable b = [[-1.0, 1.0, 4.0, 8.0], [6.0, 9.0, 10.0, 2.0], [11.0, -4.0, 5.0, -3.0]];

    foreach (row; matrixMul(a, b))
        writefln("[%(%8.2f, %)]", row);
}
