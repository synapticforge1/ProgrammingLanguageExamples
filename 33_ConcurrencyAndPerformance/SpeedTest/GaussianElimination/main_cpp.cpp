// Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
// The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
// best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
// The results go to stdout, the times to stderr.
#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <print>
#include <string_view>
#include <vector>

// n rows of n + 1 numbers, one after another.
struct Equations {
    int n, width;
    std::vector<double> numbers;

    // Whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
    explicit Equations(int n) : n(n), width(n + 1) {
        numbers.reserve(static_cast<std::size_t>(n) * width);
        std::int64_t seed = 1;
        for (int i = 0; i < n; i++) {
            std::int64_t total = 0;
            for (int j = 0; j < n; j++) {
                seed = seed * 48271 % 2147483647;
                const std::int64_t number = seed % 2001 - 1000;
                numbers.push_back(static_cast<double>(number));
                total += number * (j % 10 + 1);
            }
            numbers.push_back(static_cast<double>(total));
        }
    }

    double *row(int i) { return numbers.data() + static_cast<std::ptrdiff_t>(i) * width; }

    // Moves the row with the largest number in column k up to row k, from column `from` on. This keeps rounding errors small.
    void pivot(int k, int from) {
        int best = k;
        for (int i = k + 1; i < n; i++)
            if (std::abs(row(i)[k]) > std::abs(row(best)[k])) best = i;
        if (best != k) std::swap_ranges(row(k) + from, row(k) + width, row(best) + from);
    }

    // Finds the answers from the last one to the first.
    std::vector<double> answers() {
        std::vector<double> x(n);
        for (int i = n - 1; i >= 0; i--) {
            double rest = row(i)[n];
            for (int j = i + 1; j < n; j++) rest -= row(i)[j] * x[j];
            x[i] = rest / row(i)[i];
        }
        return x;
    }
};

// row -= factor * top, for the columns from..to-1
void subtract(double *__restrict row, const double *__restrict top, double factor, int from, int to) {
    for (int j = from; j < to; j++) row[j] -= factor * top[j];
}

// Clears one column at a time.
void row_by_row(Equations &e) {
    for (int k = 0; k < e.n; k++) {
        e.pivot(k, k);
        const double *top = e.row(k);
        for (int i = k + 1; i < e.n; i++) subtract(e.row(i), top, e.row(i)[k] / top[k], k + 1, e.width);
    }
}

// row -= the sum of eight factors, each times its own row. The eight rows lie one after another.
void subtract_eight(double *__restrict row, const double *__restrict top, std::array<double, 8> f, int width, int from) {
    for (int j = from; j < width; j++) {
        double number = row[j];
        for (int m = 0; m < 8; m++) number -= f[m] * top[m * width + j];
        row[j] = number;
    }
}

// Clears eight columns at a time.
void eight_columns(Equations &e) {
    for (int first = 0; first < e.n; first += 8) {
        const int last = std::min(first + 8, e.n);
        // Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for (int k = first; k < last; k++) {
            e.pivot(k, first);
            const double *top = e.row(k);
            for (int i = k + 1; i < e.n; i++) {
                double *row = e.row(i);
                row[k] /= top[k];
                subtract(row, top, row[k], k + 1, last);
            }
        }
        // Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for (int i = first + 1; i < last; i++)
            for (int k = first; k < i; k++) subtract(e.row(i), e.row(k), e.row(i)[k], last, e.width);
        for (int i = last; i < e.n; i++) {
            std::array<double, 8> factors;
            std::copy_n(e.row(i) + first, 8, factors.begin());
            subtract_eight(e.row(i), e.row(first), factors, e.width, last);
        }
    }
}

void report(std::string_view name, int n, void (*eliminate)(Equations &)) {
    Equations e(n);
    const auto start = std::chrono::steady_clock::now();
    eliminate(e);
    const std::vector<double> x = e.answers();
    const std::chrono::duration<double, std::milli> ms = std::chrono::steady_clock::now() - start;
    double total = 0, worst = 0;
    for (int i = 0; i < n; i++) {
        total += x[i];
        worst = std::max(worst, std::abs(x[i] - (i % 10 + 1)));
    }
    std::println("{}, {} equations: sum of the answers = {:.6f}, largest error {} 0.000000001", name, n, total,
                 worst < 1e-9 ? "below" : "NOT below");
    std::println(stderr, "{}, {} equations: {:.3f} ms", name, n, ms.count());
}

int main() {
    report("Row by row", 500, row_by_row);
    report("Fastest form", 500, eight_columns);
}
