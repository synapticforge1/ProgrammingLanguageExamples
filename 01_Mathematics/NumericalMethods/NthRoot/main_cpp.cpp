// Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The solution runs a fixed number of steps (pc); 100 is far more than the 16 or fewer these roots need.
// A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
#include <cmath>
#include <print>
#include <string>
#include <tuple>

double NthRoot(double m_nValue, double index, double guess, double pc)
{
    double result = guess;
    double result_next;
    do
    {
        result_next = (1.0/index)*((index-1.0)*result+(m_nValue)/(std::pow(result,(index-1.0))));
        result = result_next;
        pc--;
    } while (pc > 1);
    return result;
}

std::string rootName(int n)
{
    if (n == 1) return "identity";
    if (n == 2) return "square root";
    if (n == 3) return "cube root";
    return std::to_string(n) + "th root";
}

int main()
{
    const std::tuple<int, int, int> inputs[] = {{10, 5, 34}, {20, 10, 42}, {30, 2, 5}}; // precision, n, x
    std::println("Nth Root:");
    std::println("{}", std::string(50, '-'));
    for (auto [precision, n, x] : inputs)
    {
        double result = NthRoot(x, n, static_cast<double>(x) / n, 100);
        std::println("{:<40} -> {:.{}f}", std::format("{} of {} at precision {}", rootName(n), x, precision), result, precision);
    }
}
