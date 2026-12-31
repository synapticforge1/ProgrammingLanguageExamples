// Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The moments x2m, x3m and x4m are taken from x; the original takes them from the indices 0..n-1, which are equal to x in this data.
#include <algorithm>
#include <cmath>
#include <functional>
#include <numeric>
#include <print>
#include <vector>

void polyRegression(const std::vector<int>& x, const std::vector<int>& y) {
    double n = x.size();
    double xm = std::accumulate(x.begin(), x.end(), 0.0) / x.size();
    double ym = std::accumulate(y.begin(), y.end(), 0.0) / y.size();
    double x2m = std::transform_reduce(x.begin(), x.end(), 0.0, std::plus<double>{}, [](double a) { return a * a; }) / n;
    double x3m = std::transform_reduce(x.begin(), x.end(), 0.0, std::plus<double>{}, [](double a) { return a * a * a; }) / n;
    double x4m = std::transform_reduce(x.begin(), x.end(), 0.0, std::plus<double>{}, [](double a) { return a * a * a * a; }) / n;

    double xym = std::transform_reduce(x.begin(), x.end(), y.begin(), 0.0, std::plus<double>{}, std::multiplies<double>{});
    xym /= std::fmin(x.size(), y.size());

    double x2ym = std::transform_reduce(x.begin(), x.end(), y.begin(), 0.0, std::plus<double>{}, [](double a, double b) { return a * a * b; });
    x2ym /= std::fmin(x.size(), y.size());

    double sxx = x2m - xm * xm;
    double sxy = xym - xm * ym;
    double sxx2 = x3m - xm * x2m;
    double sx2x2 = x4m - x2m * x2m;
    double sx2y = x2ym - x2m * ym;

    double b = (sxy * sx2x2 - sx2y * sxx2) / (sxx * sx2x2 - sxx2 * sxx2);
    double c = (sx2y * sxx - sxy * sxx2) / (sxx * sx2x2 - sxx2 * sxx2);
    double a = ym - b * xm - c * x2m;

    std::println("Coefficients (High to Low): [{:.1f}, {:.1f}, {:.1f}]", c, b, a);
    std::println("Equation: {:.1f}x^2 + {:.1f}x + {:.1f}", c, b, a);
}

int main() {
    using namespace std;

    vector<int> x(11);
    iota(x.begin(), x.end(), 0);

    vector<int> y{ 1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321 };

    polyRegression(x, y);

    return 0;
}
