// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Transliterated from main_py.py (the Rosetta Code D solution needs the permutations2 and permutations_by_swapping1 modules, which are not available). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Whole-number results print with %.1f, as Python prints these floats.
import std.stdio;

alias Matrix = double[][];

struct Perms {
    int[][] perms;
    int[] signs;
}

// Johnson-Trotter permutations with the sign of each
Perms johnsonTrotter(int n) {
    auto p = new int[n];  // permutation
    auto q = new int[n];  // inverse permutation
    auto d = new int[n];  // direction = 1 or -1
    foreach (i; 0 .. n) { p[i] = i; q[i] = i; d[i] = -1; }
    int sign = 1;
    Perms r;

    void permute(int k) {
        if (k >= n) {
            r.perms ~= p.dup;
            r.signs ~= sign;
            sign *= -1;
            return;
        }
        permute(k + 1);
        foreach (i; 0 .. k) {
            int z = p[q[k] + d[k]];
            p[q[k]] = z;
            p[q[k] + d[k]] = k;
            q[z] = q[k];
            q[k] += d[k];
            permute(k + 1);
        }
        d[k] *= -1;
    }

    permute(0);
    return r;
}

double determinant(Matrix m) {
    auto t = johnsonTrotter(cast(int) m.length);
    double sum = 0.0;
    foreach (i, sigma; t.perms) {
        double prod = 1.0;
        foreach (j, s; sigma) prod *= m[j][s];
        sum += t.signs[i] * prod;
    }
    return sum;
}

double permanent(Matrix m) {
    auto t = johnsonTrotter(cast(int) m.length);
    double sum = 0.0;
    foreach (sigma; t.perms) {
        double prod = 1.0;
        foreach (i, s; sigma) prod *= m[i][s];
        sum += prod;
    }
    return sum;
}

void main() {
    Matrix[] matrices = [
        [[1.0]],
        [[1.0, 2.0], [3.0, 4.0]],
        [[2.0, 9.0, 4.0], [7.0, 5.0, 3.0], [6.0, 1.0, 8.0]],
        [[1.0, 2.0, 3.0, 4.0], [4.0, 5.0, 6.0, 7.0], [7.0, 8.0, 9.0, 10.0], [10.0, 11.0, 12.0, 13.0]],
    ];
    foreach (m; matrices) {
        writefln("m%d -> ", m.length);
        writefln("  determinant = %.1f", determinant(m));
        writefln("  permanent   = %.1f\n", permanent(m));
    }
}
