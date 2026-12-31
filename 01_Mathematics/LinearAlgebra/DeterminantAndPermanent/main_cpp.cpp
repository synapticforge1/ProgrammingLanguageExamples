// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Transliterated from main_py.py (the Rosetta Code C++ solution needs the external mat.hpp header, which is not available). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The Johnson-Trotter permutations of main_py.py; whole-number results print with %.1f, as Python prints these floats.
#include <cstdio>
#include <vector>
using namespace std;

typedef vector<vector<double>> Matrix;

struct Perms {
    vector<vector<int>> perms;
    vector<int> signs;
};

static void permute(int k, int n, vector<int>& p, vector<int>& q, vector<int>& d, int& sign, Perms& out) {
    if (k >= n) {
        out.perms.push_back(p);
        out.signs.push_back(sign);
        sign *= -1;
        return;
    }
    permute(k + 1, n, p, q, d, sign, out);
    for (int i = 0; i < k; i++) {
        int z = p[q[k] + d[k]];
        p[q[k]] = z;
        p[q[k] + d[k]] = k;
        q[z] = q[k];
        q[k] += d[k];
        permute(k + 1, n, p, q, d, sign, out);
    }
    d[k] *= -1;
}

static Perms johnson_trotter(int n) {
    vector<int> p(n), q(n), d(n, -1);  // permutation, inverse permutation, direction = 1 or -1
    for (int i = 0; i < n; i++) p[i] = q[i] = i;
    int sign = 1;
    Perms out;
    permute(0, n, p, q, d, sign, out);
    return out;
}

static double determinant(const Matrix& m) {
    Perms t = johnson_trotter((int)m.size());
    double sum = 0.0;
    for (size_t i = 0; i < t.perms.size(); i++) {
        double prod = 1.0;
        for (size_t j = 0; j < t.perms[i].size(); j++) prod *= m[j][t.perms[i][j]];
        sum += t.signs[i] * prod;
    }
    return sum;
}

static double permanent(const Matrix& m) {
    Perms t = johnson_trotter((int)m.size());
    double sum = 0.0;
    for (const auto& sigma : t.perms) {
        double prod = 1.0;
        for (size_t i = 0; i < sigma.size(); i++) prod *= m[i][sigma[i]];
        sum += prod;
    }
    return sum;
}

int main() {
    vector<Matrix> matrices = {
        {{1.0}},
        {{1.0, 2.0}, {3.0, 4.0}},
        {{2.0, 9.0, 4.0}, {7.0, 5.0, 3.0}, {6.0, 1.0, 8.0}},
        {{1.0, 2.0, 3.0, 4.0}, {4.0, 5.0, 6.0, 7.0}, {7.0, 8.0, 9.0, 10.0}, {10.0, 11.0, 12.0, 13.0}},
    };
    for (const auto& m : matrices) {
        printf("m%d -> \n", (int)m.size());
        printf("  determinant = %.1f\n", determinant(m));
        printf("  permanent   = %.1f\n\n", permanent(m));
    }
    return 0;
}
