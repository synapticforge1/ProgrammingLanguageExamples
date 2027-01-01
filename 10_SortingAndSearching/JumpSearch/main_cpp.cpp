// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.
#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <print>
#include <vector>

using Vec = std::vector<std::int64_t>;

static std::int64_t jump_search(const Vec &a, std::int64_t val) {
    const std::int64_t length = std::ssize(a);
    const auto jump = static_cast<std::int64_t>(std::sqrt(static_cast<double>(length)));
    std::int64_t left = 0, right = 0;
    while (left < length && a[left] <= val) {
        right = std::min(length - 1, left + jump);
        if (a[left] <= val && a[right] >= val) break;
        left += jump;
    }
    if (left >= length || a[left] > val) return -1;
    right = std::min(length - 1, right);
    for (std::int64_t i = left; i <= right && a[i] <= val; i++) {
        if (a[i] == val) return i;
    }
    return -1;
}

static void print_list(const Vec &a) {
    std::print("[");
    for (std::size_t i = 0; i < a.size(); i++) std::print("{}{}", i ? ", " : "", a[i]);
    std::println("]");
}

static void show(const Vec &a, std::int64_t val) {
    auto index = jump_search(a, val);
    if (index >= 0) std::println("{}: index {}", val, index);
    else std::println("{}: not in the list", val);
}

int main() {
    const Vec numbers{1, 2, 3, 4, 5, 6, 7, 8, 9};
    print_list(numbers);
    for (std::int64_t val : {5, 1, 9, 0, 10}) show(numbers, val);

    const Vec primes{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
    print_list(primes);
    for (std::int64_t val : {2, 3, 13, 29, 31, 1, 12, 40}) show(primes, val);
}
