// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (the Rosetta Code D solution uses a different elimination, whose last digits differ, so every language follows main_py.py). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The unused permutation sign d is left out.
import std.array : join;
import std.algorithm : map;
import std.math : abs;
import std.stdio : writeln;
import std.string : indexOf;
import std.format : format;

// %.14g (D74), plus ".0" on a whole number (Python repr)
string fmt(double x) {
    auto s = format("%.14g", x);
    return (s.indexOf('.') < 0 && s.indexOf('e') < 0) ? s ~ ".0" : s;
}

// Lower Upper Decomposition (in place); false for a singular matrix
bool ludcmp(double[][] A, int[] idx) {
    immutable n = cast(int) A.length;
    auto vv = new double[n]; // Scaling information
    foreach (i; 0 .. n) {
        double max = 0;
        foreach (j; 0 .. n) {
            immutable temp = abs(A[i][j]);
            if (temp > max) max = temp;
        }
        if (max == 0) return false; // Singular Matrix!
        vv[i] = 1 / max; // Scaling
    }
    immutable tiny = 1e-20; // in case pivot element is zero
    for (int i = 0; ; i++) {
        foreach (j; 0 .. i) {
            double sum = A[j][i];
            foreach (k; 0 .. j) sum -= A[j][k] * A[k][i];
            A[j][i] = sum;
        }
        int jmax = 0;
        double max = 0;
        foreach (j; i .. n) {
            double sum = A[j][i];
            foreach (k; 0 .. i) sum -= A[j][k] * A[k][i];
            A[j][i] = sum;
            immutable temp = vv[j] * abs(sum);
            if (temp >= max) {
                max = temp;
                jmax = j;
            }
        }
        if (i <= jmax) {
            foreach (j; 0 .. n) {
                immutable temp = A[jmax][j];
                A[jmax][j] = A[i][j];
                A[i][j] = temp;
            }
            vv[jmax] = vv[i];
        }
        idx[i] = jmax;
        if (i == n - 1) break;
        double t = A[i][i];
        if (t == 0) A[i][i] = t = tiny;
        t = 1 / t;
        foreach (j; i + 1 .. n) A[j][i] *= t;
    }
    return true;
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
void lubksb(double[][] A, int[] idx, double[] b) {
    immutable n = cast(int) idx.length;
    int ii = -1;
    foreach (i; 0 .. n) {
        immutable ix = idx[i];
        double sum = b[ix];
        b[ix] = b[i];
        if (ii > -1) {
            foreach (j; ii .. i) sum -= A[i][j] * b[j];
        } else if (sum != 0) {
            ii = i;
        }
        b[i] = sum;
    }
    for (int i = n - 1; i >= 0; i--) {
        double sum = b[i];
        foreach (j; i + 1 .. n) sum -= A[i][j] * b[j];
        b[i] = sum / A[i][i];
    }
}

void main() {
    double[][] A = [
        [1.00, 0.00, 0.00,  0.00,  0.00,   0.00],
        [1.00, 0.63, 0.39,  0.25,  0.16,   0.10],
        [1.00, 1.26, 1.58,  1.98,  2.49,   3.13],
        [1.00, 1.88, 3.55,  6.70, 12.62,  23.80],
        [1.00, 2.51, 6.32, 15.88, 39.90, 100.28],
        [1.00, 3.14, 9.87, 31.01, 97.41, 306.02]
    ];
    double[] b = [-0.01, 0.61, 0.91, 0.99, 0.60, 0.02];
    auto idx = new int[A.length];
    if (!ludcmp(A, idx)) return;
    lubksb(A, idx, b);
    writeln("[", b.map!(fmt).join(", "), "]");
}
