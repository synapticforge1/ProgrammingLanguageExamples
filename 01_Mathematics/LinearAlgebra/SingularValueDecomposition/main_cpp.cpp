// Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
// Transliterated from main_v.v (the Rosetta Code C++ solutions need GSL or Eigen, which verify does not install, so this uses the one-sided Jacobi method of the Rosetta Code V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Needs m >= n. Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it). Every value prints rounded to 14 significant digits (D74). Fused multiply-add is switched off so the last digits match the other languages.
#pragma STDC FP_CONTRACT OFF
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <iostream>
#include <numeric>
#include <string>
#include <vector>

using Matrix = std::vector<std::vector<double>>;

// %.14g (exact rounding, ties to even), plus ".0" on a whole number (Python's repr)
std::string fmt(double x)
{
    char buf[64];
    std::snprintf(buf, sizeof buf, "%.14g", x);
    std::string s = buf;
    if (s.find('.') == std::string::npos && s.find('e') == std::string::npos)
        s += ".0";
    return s;
}

std::string row_text(const std::vector<double>& r)
{
    std::string s = "[";
    for (size_t j = 0; j < r.size(); j++)
        s += (j ? ", " : "") + fmt(r[j]);
    return s + "]";
}

// a = u * diag(sigma) * vt
void svd(const Matrix& a, Matrix& u, std::vector<double>& sigma, Matrix& vt)
{
    int m = a.size(), n = a[0].size();
    Matrix w = a;
    Matrix v(n, std::vector<double>(n, 0.0));
    for (int i = 0; i < n; i++) v[i][i] = 1.0;
    for (int sweep = 0; sweep < 100; sweep++) {
        double off = 0.0;
        for (int p = 0; p < n - 1; p++) {
            for (int q = p + 1; q < n; q++) {
                double alpha = 0.0, beta = 0.0, gamma = 0.0;
                for (int i = 0; i < m; i++) {
                    alpha += w[i][p] * w[i][p];
                    beta += w[i][q] * w[i][q];
                    gamma += w[i][p] * w[i][q];
                }
                off = std::fmax(off, std::fabs(gamma));
                if (alpha == 0.0 || beta == 0.0 || std::fabs(gamma) <= 1e-14 * std::sqrt(alpha * beta)) continue;
                double zeta = (beta - alpha) / (2.0 * gamma);
                double t = std::copysign(1.0 / (std::fabs(zeta) + std::sqrt(1.0 + zeta * zeta)), zeta);
                double c = 1.0 / std::sqrt(1.0 + t * t);
                double s = c * t;
                for (int i = 0; i < m; i++) {
                    double wp = w[i][p], wq = w[i][q];
                    w[i][p] = c * wp - s * wq;
                    w[i][q] = s * wp + c * wq;
                }
                for (int i = 0; i < n; i++) {
                    double vp = v[i][p], vq = v[i][q];
                    v[i][p] = c * vp - s * vq;
                    v[i][q] = s * vp + c * vq;
                }
            }
        }
        if (off < 1e-13) break;
    }
    std::vector<double> sg(n);
    Matrix uu(m, std::vector<double>(n, 0.0));
    for (int j = 0; j < n; j++) {
        double norm = 0.0;
        for (int i = 0; i < m; i++) norm += w[i][j] * w[i][j];
        sg[j] = std::sqrt(norm);
        if (sg[j] > 0.0)
            for (int i = 0; i < m; i++) uu[i][j] = w[i][j] / sg[j];
    }
    std::vector<int> order(n);
    std::iota(order.begin(), order.end(), 0);
    std::stable_sort(order.begin(), order.end(), [&](int x, int y) { return sg[x] > sg[y]; });
    u.assign(m, std::vector<double>(n, 0.0));
    vt.assign(n, std::vector<double>(n, 0.0));
    sigma.assign(n, 0.0);
    for (int nj = 0; nj < n; nj++) {
        int oj = order[nj];
        sigma[nj] = sg[oj];
        for (int i = 0; i < m; i++) u[i][nj] = uu[i][oj];
        for (int i = 0; i < n; i++) vt[nj][i] = v[i][oj];
    }
    for (int j = 0; j < n; j++) {
        double first = 0.0;
        for (int i = 0; i < m; i++)
            if (std::fabs(u[i][j]) > 1e-9) { first = u[i][j]; break; }
        if (first < 0.0) {
            for (int i = 0; i < m; i++) u[i][j] = -u[i][j];
            for (int i = 0; i < n; i++) vt[j][i] = -vt[j][i];
        }
    }
}

int main()
{
    std::vector<Matrix> data = {
        {{3, 0}, {4, 5}},
        {{1, 2}, {4, 5}, {5, 3}},
    };
    for (size_t idx = 0; idx < data.size(); idx++) {
        const Matrix& a = data[idx];
        int m = a.size(), n = a[0].size();
        Matrix u, vt;
        std::vector<double> sigma;
        svd(a, u, sigma, vt);
        if (idx > 0) std::cout << "\n";
        std::cout << "A (" << m << " x " << n << "):\n";
        for (auto& r : a) std::cout << row_text(r) << "\n";
        std::cout << "\nU Factor:\n";
        for (auto& r : u) std::cout << row_text(r) << "\n";
        std::cout << "\nSingular Values:\n" << row_text(sigma) << "\n";
        std::cout << "\nVT Factor:\n";
        for (auto& r : vt) std::cout << row_text(r) << "\n";
        double err = 0.0;
        for (int i = 0; i < m; i++)
            for (int j = 0; j < n; j++) {
                double sum = 0.0;
                for (int k = 0; k < n; k++) sum += u[i][k] * sigma[k] * vt[k][j];
                err = std::fmax(err, std::fabs(sum - a[i][j]));
            }
        std::cout << "\nU * Sigma * VT reproduces A: " << (err < 1e-12 ? "yes" : "no") << "\n";
    }
    return 0;
}
