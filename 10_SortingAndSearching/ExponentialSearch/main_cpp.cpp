// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
#include <algorithm>
#include <cstdint>
#include <print>
#include <span>
#include <vector>

using List = std::span<const std::int64_t>;

static std::int64_t binary_search(List lys, std::int64_t val) {
    std::int64_t first = 0;
    std::int64_t last = std::ssize(lys) - 1;
    std::int64_t index = -1;
    while (first <= last && index == -1) {
        std::int64_t mid = (first + last) / 2;
        if (lys[mid] == val) {
            index = mid;
        } else if (val < lys[mid]) {
            last = mid - 1;
        } else {
            first = mid + 1;
        }
    }
    return index;
}

static std::int64_t exponential_search(List lys, std::int64_t val) {
    if (lys[0] == val) return 0;
    std::size_t index = 1;
    while (index < lys.size() && lys[index] <= val) index *= 2;
    return binary_search(lys.first(std::min(index, lys.size())), val);
}

static void show(List lys, std::int64_t val) {
    std::int64_t index = exponential_search(lys, val);
    if (index >= 0) std::println("{}: index {}", val, index);
    else std::println("{}: not in the list", val);
}

int main() {
    const std::vector<std::int64_t> numbers{1, 2, 3, 4, 5, 6, 7, 8};
    std::println("{}", numbers);
    for (std::int64_t val : {3, 1, 8, 0, 9}) show(numbers, val);

    const std::vector<std::int64_t> primes{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
    std::println("{}", primes);
    for (std::int64_t val : {2, 3, 13, 29, 31, 1, 12, 40}) show(primes, val);
}
