// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
#include <algorithm>
#include <cstdint>
#include <print>
#include <span>
#include <vector>

using List = std::span<const std::int64_t>;

static std::int64_t fibonacci_search(List lys, std::int64_t val) {
    const std::int64_t n = std::ssize(lys);
    std::int64_t fib_m_minus_2 = 0;
    std::int64_t fib_m_minus_1 = 1;
    std::int64_t fib_m = fib_m_minus_1 + fib_m_minus_2;
    while (fib_m < n) {
        fib_m_minus_2 = fib_m_minus_1;
        fib_m_minus_1 = fib_m;
        fib_m = fib_m_minus_1 + fib_m_minus_2;
    }
    std::int64_t index = -1;
    while (fib_m > 1) {
        std::int64_t i = std::min(index + fib_m_minus_2, n - 1);
        if (lys[i] < val) {
            fib_m = fib_m_minus_1;
            fib_m_minus_1 = fib_m_minus_2;
            fib_m_minus_2 = fib_m - fib_m_minus_1;
            index = i;
        } else if (lys[i] > val) {
            fib_m = fib_m_minus_2;
            fib_m_minus_1 = fib_m_minus_1 - fib_m_minus_2;
            fib_m_minus_2 = fib_m - fib_m_minus_1;
        } else {
            return i;
        }
    }
    if (fib_m_minus_1 != 0 && index < n - 1 && lys[index + 1] == val) return index + 1;
    return -1;
}

static void show(List lys, std::int64_t val) {
    std::int64_t index = fibonacci_search(lys, val);
    if (index >= 0) std::println("{}: index {}", val, index);
    else std::println("{}: not in the list", val);
}

int main() {
    const std::vector<std::int64_t> numbers{1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11};
    std::println("{}", numbers);
    for (std::int64_t val : {6, 1, 11, 0, 12}) show(numbers, val);

    const std::vector<std::int64_t> primes{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
    std::println("{}", primes);
    for (std::int64_t val : {2, 3, 13, 29, 31, 1, 12, 40}) show(primes, val);
}
