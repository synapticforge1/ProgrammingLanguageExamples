// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py (the Rosetta Code C++ solution uses a different elimination, whose last digits differ, so every language follows main_py.py). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Each value prints rounded to 14 significant digits with snprintf %.14g (D74); the unused permutation sign d is left out.
#include <cmath>
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>

// no fused multiply-add: the last digits of this ill-conditioned system change with it, and the other languages never fuse
#pragma STDC FP_CONTRACT OFF

using Matrix = std::vector<std::vector<double>>;

// %.14g (exact rounding, ties to even; D74), plus ".0" on a whole number (Python's repr)
std::string fmt(double x) {
    char buf[64];
    std::snprintf(buf, sizeof buf, "%.14g", x);
    std::string s = buf;
    if (s.find('.') == std::string::npos && s.find('e') == std::string::npos) s += ".0";
    return s;
}

// Lower Upper Decomposition (in place); returns false for a singular matrix
bool ludcmp(Matrix &A, std::vector<int> &idx) {
    size_t n = A.size();
    std::vector<double> vv(n);
    for (size_t i = 0; i < n; i++) {
        double max = 0;
        for (size_t j = 0; j < n; j++) {
            double temp = std::abs(A[i][j]);
            if (temp > max) max = temp;
        }
        if (max == 0) return false; // Singular Matrix!
        vv[i] = 1 / max; // Scaling
    }
    double tiny = 1e-20; // in case pivot element is zero
    for (size_t i = 0;; i++) {
        for (size_t j = 0; j < i; j++) {
            double sum = A[j][i];
            for (size_t k = 0; k < j; k++) sum -= A[j][k] * A[k][i];
            A[j][i] = sum;
        }
        size_t jmax = 0;
        double max = 0;
        for (size_t j = i; j < n; j++) {
            double sum = A[j][i];
            for (size_t k = 0; k < i; k++) sum -= A[j][k] * A[k][i];
            A[j][i] = sum;
            double temp = vv[j] * std::abs(sum);
            if (temp >= max) {
                max = temp;
                jmax = j;
            }
        }
        if (i <= jmax) {
            for (size_t j = 0; j < n; j++) std::swap(A[jmax][j], A[i][j]);
            vv[jmax] = vv[i];
        }
        idx[i] = (int)jmax;
        if (i == n - 1) break;
        double temp = A[i][i];
        if (temp == 0) A[i][i] = temp = tiny;
        temp = 1 / temp;
        for (size_t j = i + 1; j < n; j++) A[j][i] *= temp;
    }
    return true;
}

// Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
void lubksb(const Matrix &A, const std::vector<int> &idx, std::vector<double> &b) {
    int n = (int)idx.size();
    int ii = -1;
    for (int i = 0; i < n; i++) {
        int ix = idx[i];
        double sum = b[ix];
        b[ix] = b[i];
        if (ii > -1)
            for (int j = ii; j < i; j++) sum -= A[i][j] * b[j];
        else if (sum != 0)
            ii = i;
        b[i] = sum;
    }
    for (int i = n - 1; i >= 0; i--) {
        double sum = b[i];
        for (int j = i + 1; j < n; j++) sum -= A[i][j] * b[j];
        b[i] = sum / A[i][i];
    }
}

int main() {
    Matrix A = {
        {1.00, 0.00, 0.00,  0.00,  0.00,   0.00},
        {1.00, 0.63, 0.39,  0.25,  0.16,   0.10},
        {1.00, 1.26, 1.58,  1.98,  2.49,   3.13},
        {1.00, 1.88, 3.55,  6.70, 12.62,  23.80},
        {1.00, 2.51, 6.32, 15.88, 39.90, 100.28},
        {1.00, 3.14, 9.87, 31.01, 97.41, 306.02}
    };
    std::vector<double> b = {-0.01, 0.61, 0.91, 0.99, 0.60, 0.02};
    std::vector<int> idx(A.size());
    if (!ludcmp(A, idx)) return 0;
    lubksb(A, idx, b);
    std::cout << "[";
    for (size_t i = 0; i < b.size(); i++) std::cout << (i ? ", " : "") << fmt(b[i]);
    std::cout << "]\n";
    return 0;
}
