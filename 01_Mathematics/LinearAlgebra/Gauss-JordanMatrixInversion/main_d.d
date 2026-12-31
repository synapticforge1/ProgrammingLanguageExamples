// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.format;
import std.array;
import std.algorithm;

alias Matrix = double[][];

// note: this mutates the matrix in place
void toReducedRowEchelonForm(Matrix m) {
    size_t lead = 0;
    immutable rowCount = m.length, colCount = m[0].length;
    foreach (r; 0 .. rowCount) {
        if (colCount <= lead) return;
        size_t i = r;
        while (m[i][lead] == 0) {
            i++;
            if (rowCount == i) {
                i = r;
                lead++;
                if (colCount == lead) return;
            }
        }
        swap(m[i], m[r]);
        immutable div = m[r][lead];
        if (div != 0) {
            foreach (j; 0 .. colCount) m[r][j] /= div;
        }
        foreach (k; 0 .. rowCount) {
            if (k != r) {
                immutable mult = m[k][lead];
                foreach (j; 0 .. colCount) m[k][j] -= m[r][j] * mult;
            }
        }
        lead++;
    }
}

Matrix inverse(Matrix m) {
    immutable len = m.length;
    foreach (row; m) assert(row.length == len, "Not a square matrix");
    auto aug = new Matrix(len);
    foreach (i; 0 .. len) {
        aug[i] = new double[2 * len];
        aug[i][] = 0.0;
        aug[i][0 .. len] = m[i][];
        // augment by identity matrix to the right
        aug[i][i + len] = 1.0;
    }
    toReducedRowEchelonForm(aug);
    auto inv = new Matrix(len);
    foreach (i; 0 .. len) inv[i] = aug[i][len .. $].dup;
    return inv;
}

void printf(Matrix m, string title) {
    writeln(title);
    writeln();
    immutable n = m.length;
    foreach (r; 0 .. n) {
        string[] vals;
        foreach (v; m[r]) vals ~= format("%10.6f", v);
        writeln((r == 0 ? "[[" : " [") ~ vals.join(" ") ~ (r == n - 1 ? "]]" : "]"));
    }
    writeln();
}

void main() {
    Matrix a = [
        [1.0, 2.0, 3.0],
        [4.0, 1.0, 6.0],
        [7.0, 8.0, 9.0],
    ];
    printf(inverse(a), "Inverse of A is :");

    Matrix b = [
        [2.0, -1.0, 0.0],
        [-1.0, 2.0, -1.0],
        [0.0, -1.0, 2.0],
    ];
    printf(inverse(b), "Inverse of B is :");
}
