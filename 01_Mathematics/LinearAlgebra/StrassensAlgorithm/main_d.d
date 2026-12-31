// Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
// Transliterated from main_go.go (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The matrices print like main_py.py (whole numbers after rounding).
import std.stdio;
import std.math : round;
import std.array : join;
import std.conv : to;

alias Matrix = double[][];

size_t rows(Matrix m) { return m.length; }
size_t cols(Matrix m) { return m[0].length; }

Matrix add(Matrix a, Matrix b) {
    assert(a.rows == b.rows && a.cols == b.cols, "Matrices must have the same dimensions.");
    auto c = new Matrix(a.rows);
    foreach (i; 0 .. a.rows) {
        c[i] = new double[a.cols];
        foreach (j; 0 .. a.cols) c[i][j] = a[i][j] + b[i][j];
    }
    return c;
}

Matrix sub(Matrix a, Matrix b) {
    assert(a.rows == b.rows && a.cols == b.cols, "Matrices must have the same dimensions.");
    auto c = new Matrix(a.rows);
    foreach (i; 0 .. a.rows) {
        c[i] = new double[a.cols];
        foreach (j; 0 .. a.cols) c[i][j] = a[i][j] - b[i][j];
    }
    return c;
}

Matrix mul(Matrix a, Matrix b) {
    assert(a.cols == b.rows, "Cannot multiply these matrices.");
    auto c = new Matrix(a.rows);
    foreach (i; 0 .. a.rows) {
        c[i] = new double[b.cols];
        c[i][] = 0.0;
        foreach (j; 0 .. b.cols)
            foreach (k; 0 .. b.rows) c[i][j] += a[i][k] * b[k][j];
    }
    return c;
}

// Prints like Python: [[19, 22], [43, 50]]; every value is rounded to a whole number.
string toString(Matrix m) {
    string[] rowTexts;
    foreach (row; m) {
        string[] cells;
        foreach (v; row) cells ~= to!string(cast(long) round(v));
        rowTexts ~= "[" ~ cells.join(", ") ~ "]";
    }
    return "[" ~ rowTexts.join(", ") ~ "]";
}

// Quarter k (0..3: top-left, top-right, bottom-left, bottom-right).
Matrix quarter(Matrix m, size_t k) {
    size_t h = m.rows / 2;
    size_t r0 = (k / 2) * h, c0 = (k % 2) * h;
    auto q = new Matrix(h);
    foreach (i; 0 .. h) {
        q[i] = new double[h];
        foreach (j; 0 .. h) q[i][j] = m[r0 + i][c0 + j];
    }
    return q;
}

Matrix fromQuarters(Matrix[4] q) {
    size_t h = q[0].rows;
    auto m = new Matrix(2 * h);
    foreach (i; 0 .. 2 * h) m[i] = new double[2 * h];
    foreach (k; 0 .. 4) {
        size_t r0 = (k / 2) * h, c0 = (k % 2) * h;
        foreach (i; 0 .. h)
            foreach (j; 0 .. h) m[r0 + i][c0 + j] = q[k][i][j];
    }
    return m;
}

Matrix strassen(Matrix a, Matrix b) {
    assert(a.rows == a.cols && b.rows == b.cols && a.rows == b.rows, "Matrices must be square and of equal size.");
    assert(a.rows != 0 && (a.rows & (a.rows - 1)) == 0, "Size of matrices must be a power of two.");
    if (a.rows == 1) return mul(a, b);

    Matrix[4] qa, qb;
    foreach (k; 0 .. 4) {
        qa[k] = quarter(a, k);
        qb[k] = quarter(b, k);
    }
    auto p1 = strassen(sub(qa[1], qa[3]), add(qb[2], qb[3]));
    auto p2 = strassen(add(qa[0], qa[3]), add(qb[0], qb[3]));
    auto p3 = strassen(sub(qa[0], qa[2]), add(qb[0], qb[1]));
    auto p4 = strassen(add(qa[0], qa[1]), qb[3]);
    auto p5 = strassen(qa[0], sub(qb[1], qb[3]));
    auto p6 = strassen(qa[3], sub(qb[2], qb[0]));
    auto p7 = strassen(add(qa[2], qa[3]), qb[0]);
    Matrix[4] q;
    q[0] = add(sub(add(p1, p2), p4), p6);
    q[1] = add(p4, p5);
    q[2] = add(p6, p7);
    q[3] = sub(add(sub(p2, p3), p5), p7);
    return fromQuarters(q);
}

void main() {
    Matrix a = [[1.0, 2.0], [3.0, 4.0]];
    Matrix b = [[5.0, 6.0], [7.0, 8.0]];
    Matrix c = [[1.0, 1.0, 1.0, 1.0], [2.0, 4.0, 8.0, 16.0], [3.0, 9.0, 27.0, 81.0], [4.0, 16.0, 64.0, 256.0]];
    Matrix d = [[4.0, -3.0, 4.0 / 3, -1.0 / 4], [-13.0 / 3, 19.0 / 4, -7.0 / 3, 11.0 / 24],
                [3.0 / 2, -2.0, 7.0 / 6, -1.0 / 4], [-1.0 / 6, 1.0 / 4, -1.0 / 6, 1.0 / 24]];
    Matrix e = [[1.0, 2.0, 3.0, 4.0], [5.0, 6.0, 7.0, 8.0], [9.0, 10.0, 11.0, 12.0], [13.0, 14.0, 15.0, 16.0]];
    Matrix f = [[1.0, 0.0, 0.0, 0.0], [0.0, 1.0, 0.0, 0.0], [0.0, 0.0, 1.0, 0.0], [0.0, 0.0, 0.0, 1.0]];

    writeln("Naive matrix multiplication:");
    writeln("  a * b = ", mul(a, b).toString());
    writeln("  c * d = ", mul(c, d).toString());
    writeln("  e * f = ", mul(e, f).toString());
    writeln("Strassen's matrix multiplication:");
    writeln("  a * b = ", strassen(a, b).toString());
    writeln("  c * d = ", strassen(c, d).toString());
    writeln("  e * f = ", strassen(e, f).toString());
}
