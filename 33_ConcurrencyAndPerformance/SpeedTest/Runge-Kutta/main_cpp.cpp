// Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
// A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
// extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
// The results go to stdout, the times to stderr.
#include <array>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <print>
#include <string_view>
#include <vector>

// Keeps a * b + c as two roundings on every processor, so the results are the same everywhere.
#pragma STDC FP_CONTRACT OFF

constexpr double END = 10;

double slope(double t, double y) { return t * std::sqrt(y); }

// The textbook form: works for any slope function and keeps every point.
template <typename Slope>
double general(Slope f, int steps) {
    const double h = END / steps;
    std::vector<double> ys{1.0};
    ys.reserve(steps + 1);
    for (int i = 0; i < steps; i++) {
        const double t = i * h, y = ys.back();
        const double k1 = h * f(t, y);
        const double k2 = h * f(t + h / 2, y + k1 / 2);
        const double k3 = h * f(t + h / 2, y + k2 / 2);
        const double k4 = h * f(t + h, y + k3);
        ys.push_back(y + (k1 + 2 * k2 + 2 * k3 + k4) / 6);
    }
    return ys.back();
}

// The same method with the slope written into the loop, and only the last point kept.
double written_out(double y, int steps) {
    const double h = END / steps, half = h / 2, sixth = h / 6;
    for (int i = 0; i < steps; i++) {
        const double t = i * h, mid = t + half;
        const double a = t * std::sqrt(y);
        const double b = mid * std::sqrt(y + half * a);
        const double c = mid * std::sqrt(y + half * b);
        const double d = (t + h) * std::sqrt(y + h * c);
        y += sixth * (a + 2 * (b + c) + d);
    }
    return y;
}

// Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
template <typename Slope>
double extrapolation(Slope f, int steps) {
    const double h = END / steps;
    double y = 1;
    std::array<double, 7> table{};
    for (int i = 0; i < steps; i++) {
        const double t = i * h, first = f(t, y);
        for (int k = 0; k < 7; k++) {
            const int parts = 2 * (k + 1);
            const double part = h / parts;
            double before = y, now = y + part * first;
            for (int s = 1; s < parts; s++) {
                const double next = before + 2 * part * f(t + s * part, now);
                before = now;
                now = next;
            }
            table[k] = (before + now + part * f(t + h, now)) / 2;
            for (int j = k - 1; j >= 0; j--) {
                const double ratio = static_cast<double>(parts) / (2 * (j + 1));
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1);
            }
        }
        y = table[0];
    }
    return y;
}

// Finishes one start value before it begins the next.
void one_by_one(std::vector<double> &ys, int steps) {
    for (double &y : ys) y = written_out(y, steps);
}

// Takes every start value one step further, then does the next step. The values do not depend on each other, so the compiler
// turns the inner loop into vector instructions.
void side_by_side(std::vector<double> &ys, int steps) {
    const double h = END / steps, half = h / 2, sixth = h / 6;
    for (int step = 0; step < steps; step++) {
        const double t = step * h, mid = t + half, end = t + h;
        for (double &y : ys) {
            const double a = t * std::sqrt(y);
            const double b = mid * std::sqrt(y + half * a);
            const double c = mid * std::sqrt(y + half * b);
            const double d = end * std::sqrt(y + h * c);
            y += sixth * (a + 2 * (b + c) + d);
        }
    }
}

using Milliseconds = std::chrono::duration<double, std::milli>;

template <typename Solve>
void report_one(std::string_view name, int steps, Solve solve) {
    const auto start = std::chrono::steady_clock::now();
    const double y = solve(steps);
    const Milliseconds ms = std::chrono::steady_clock::now() - start;
    // Neighbouring doubles near 676 are 2^-43 apart, so this is a whole number.
    const int units = static_cast<int>((y - 676) * 0x1p43);
    std::println("One start value, {}, {} steps: y(10) = {:.6f}, off by {} units in the last place", name, steps, y, units);
    std::println(stderr, "One start value, {}, {} steps: {:.3f} ms", name, steps, ms.count());
}

template <typename Solve>
void report_many(std::string_view name, int steps, Solve solve) {
    std::vector<double> ys(1000);
    for (int i = 0; double &y : ys) y = 1 + i++ / 100.0;
    const auto start = std::chrono::steady_clock::now();
    solve(ys, steps);
    const Milliseconds ms = std::chrono::steady_clock::now() - start;
    double total = 0;
    for (double y : ys) total += y;
    std::println("{} start values, {}, {} steps: sum of y(10) = {:.6f}", ys.size(), name, steps, total);
    std::println(stderr, "{} start values, {}, {} steps: {:.3f} ms", ys.size(), name, steps, ms.count());
}

int main() {
    report_one("general", 1000000, [](int steps) { return general(slope, steps); });
    report_one("written out", 1000000, [](int steps) { return written_out(1, steps); });
    report_one("extrapolation", 10, [](int steps) { return extrapolation(slope, steps); });
    report_many("one by one", 1000, one_by_one);
    report_many("side by side", 1000, side_by_side);
}
