// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One-sided Jacobi method, needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits with %.14g (D74).
import std.stdio, std.format, std.string, std.array, std.algorithm, std.math, std.conv, std.range;

// %.14g, plus ".0" on a whole number (Python's repr)
string fmt(double x) {
    auto s = format("%.14g", x);
    return (s.indexOf('.') < 0 && s.indexOf('e') < 0) ? s ~ ".0" : s;
}

string rowText(const double[] r) {
    return "[" ~ r.map!(x => fmt(x)).join(", ") ~ "]";
}

double[][] zeros(size_t r, size_t c) {
    auto m = new double[][](r);
    foreach (ref row; m) row = new double[](c);
    foreach (ref row; m) row[] = 0.0;
    return m;
}

// a = u * diag(sigma) * vt
void svd(double[][] a, out double[][] u, out double[] sigma, out double[][] vt) {
    size_t m = a.length, n = a[0].length;
    auto w = zeros(m, n);
    foreach (i; 0 .. m) w[i][] = a[i][];
    auto v = zeros(n, n);
    foreach (i; 0 .. n) v[i][i] = 1.0;
    foreach (sweep; 0 .. 100) {
        double off = 0.0;
        foreach (p; 0 .. n - 1) {
            foreach (q; p + 1 .. n) {
                double alpha = 0.0, beta = 0.0, gamma = 0.0;
                foreach (i; 0 .. m) {
                    alpha += w[i][p] * w[i][p];
                    beta += w[i][q] * w[i][q];
                    gamma += w[i][p] * w[i][q];
                }
                off = fmax(off, fabs(gamma));
                if (alpha == 0.0 || beta == 0.0 || fabs(gamma) <= 1e-14 * sqrt(alpha * beta)) continue;
                double zeta = (beta - alpha) / (2.0 * gamma);
                double t = copysign(1.0 / (fabs(zeta) + sqrt(1.0 + zeta * zeta)), zeta);
                double c = 1.0 / sqrt(1.0 + t * t);
                double s = c * t;
                foreach (i; 0 .. m) {
                    double wp = w[i][p], wq = w[i][q];
                    w[i][p] = c * wp - s * wq;
                    w[i][q] = s * wp + c * wq;
                }
                foreach (i; 0 .. n) {
                    double vp = v[i][p], vq = v[i][q];
                    v[i][p] = c * vp - s * vq;
                    v[i][q] = s * vp + c * vq;
                }
            }
        }
        if (off < 1e-13) break;
    }
    auto sg = new double[](n);
    auto uu = zeros(m, n);
    foreach (j; 0 .. n) {
        double norm = 0.0;
        foreach (i; 0 .. m) norm += w[i][j] * w[i][j];
        sg[j] = sqrt(norm);
        if (sg[j] > 0.0)
            foreach (i; 0 .. m) uu[i][j] = w[i][j] / sg[j];
    }
    auto order = iota(n).array;
    order.sort!((x, y) => sg[x] > sg[y], SwapStrategy.stable);
    u = zeros(m, n);
    vt = zeros(n, n);
    sigma = new double[](n);
    foreach (nj, oj; order) {
        sigma[nj] = sg[oj];
        foreach (i; 0 .. m) u[i][nj] = uu[i][oj];
        foreach (i; 0 .. n) vt[nj][i] = v[i][oj];
    }
    foreach (j; 0 .. n) {
        double first = 0.0;
        foreach (i; 0 .. m)
            if (fabs(u[i][j]) > 1e-9) { first = u[i][j]; break; }
        if (first < 0.0) {
            foreach (i; 0 .. m) u[i][j] = -u[i][j];
            foreach (i; 0 .. n) vt[j][i] = -vt[j][i];
        }
    }
}

void main() {
    double[][][] data = [
        [[3, 0], [4, 5]],
        [[1, 2], [4, 5], [5, 3]],
    ];
    foreach (idx, a; data) {
        size_t m = a.length, n = a[0].length;
        double[][] u, vt;
        double[] sigma;
        svd(a, u, sigma, vt);
        if (idx > 0) writeln();
        writefln("A (%d x %d):", m, n);
        foreach (r; a) writeln(rowText(r));
        writeln("\nU Factor:");
        foreach (r; u) writeln(rowText(r));
        writeln("\nSingular Values:");
        writeln(rowText(sigma));
        writeln("\nVT Factor:");
        foreach (r; vt) writeln(rowText(r));
        double err = 0.0;
        foreach (i; 0 .. m)
            foreach (j; 0 .. n) {
                double sum = 0.0;
                foreach (k; 0 .. n) sum += u[i][k] * sigma[k] * vt[k][j];
                err = fmax(err, fabs(sum - a[i][j]));
            }
        writeln("\nU * Sigma * VT reproduces A: ", err < 1e-12 ? "yes" : "no");
    }
}
