// Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The covariance of r, as in main_py.py, is added; it is printed with 4 significant digits, which every optimiser reaches.
#include <cmath>
#include <functional>
#include <print>

constexpr double K = 7.8e9;
constexpr int n0 = 27;
constexpr double actual[] = {
    27, 27, 27, 44, 44, 59, 59, 59, 59, 59, 59, 59, 59, 60, 60,
    61, 61, 66, 83, 219, 239, 392, 534, 631, 897, 1350, 2023, 2820,
    4587, 6067, 7823, 9826, 11946, 14554, 17372, 20615, 24522, 28273,
    31491, 34933, 37552, 40540, 43105, 45177, 60328, 64543, 67103,
    69265, 71332, 73327, 75191, 75723, 76719, 77804, 78812, 79339,
    80132, 80995, 82101, 83365, 85203, 87024, 89068, 90664, 93077,
    95316, 98172, 102133, 105824, 109695, 114232, 118610, 125497,
    133852, 143227, 151367, 167418, 180096, 194836, 213150, 242364,
    271106, 305117, 338133, 377918, 416845, 468049, 527767, 591704,
    656866, 715353, 777796, 851308, 928436, 1000249, 1082054, 1174652
};

double f(double r) {
    double sq = 0;
    constexpr size_t len = std::size(actual);
    for (size_t i = 0; i < len; ++i) {
        double eri = std::exp(r * i);
        double guess = (n0 * eri)/(1 + n0 * (eri - 1)/K);
        double diff = guess - actual[i];
        sq += diff * diff;
    }
    return sq;
}

double solve(std::function<double(double)> fn, double guess=0.5, double epsilon=0) {
    for (double delta = guess ? guess : 1, f0 = fn(guess), factor = 2;
             delta > epsilon && guess != guess - delta;
             delta *= factor) {
        double nf = fn(guess - delta);
        if (nf < f0) {
            f0 = nf;
            guess -= delta;
        } else {
            nf = fn(guess + delta);
            if (nf < f0) {
                f0 = nf;
                guess += delta;
            } else
                factor = 0.5;
        }
    }
    return guess;
}

// the variance of the residuals, f(r) / (size - 1), divided by the sum of the squared slopes d guess / d r
double covariance(double r) {
    double slopes = 0;
    constexpr size_t len = std::size(actual);
    for (size_t i = 0; i < len; ++i) {
        double eri = std::exp(r * i);
        double denom = 1 + n0 * (eri - 1)/K;
        double slope = n0 * i * eri * (1 - n0/K)/(denom * denom);
        slopes += slope * slope;
    }
    return f(r)/(len - 1)/slopes;
}

int main() {
    double r = solve(f);
    double R0 = std::exp(12 * r);
    std::println("The r for the world Covid-19 data is: [{:.8f}] , with covariance of [[{:.3e}]]", r, covariance(r));
    std::println("The calculated R0 is then [{:.7f}]", R0);
    return 0;
}
