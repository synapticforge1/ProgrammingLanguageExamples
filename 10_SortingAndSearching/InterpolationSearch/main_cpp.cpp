// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.
#include <cstddef>
#include <cstdint>
#include <print>
#include <vector>

using Vec = std::vector<std::int64_t>;

static std::int64_t interpolation_search(const Vec &a, std::int64_t val) {
    std::int64_t low = 0, high = std::ssize(a) - 1;
    while (low <= high && val >= a[low] && val <= a[high]) {
        if (a[low] == a[high]) return low;  // val lies between two equal numbers, so it is that number
        auto index = low + static_cast<std::int64_t>(
            static_cast<double>(high - low) / static_cast<double>(a[high] - a[low]) * static_cast<double>(val - a[low]));
        if (a[index] == val) return index;
        if (a[index] < val) low = index + 1;
        else high = index - 1;
    }
    return -1;
}

static void print_list(const Vec &a) {
    std::print("[");
    for (std::size_t i = 0; i < a.size(); i++) std::print("{}{}", i ? ", " : "", a[i]);
    std::println("]");
}

static void show(const Vec &a, std::int64_t val) {
    auto index = interpolation_search(a, val);
    if (index >= 0) std::println("{}: index {}", val, index);
    else std::println("{}: not in the list", val);
}

int main() {
    const Vec numbers{1, 2, 3, 4, 5, 6, 7, 8};
    print_list(numbers);
    for (std::int64_t val : {6, 1, 8, 0, 9}) show(numbers, val);

    const Vec primes{2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
    print_list(primes);
    for (std::int64_t val : {2, 3, 13, 29, 31, 1, 12, 40}) show(primes, val);

    const Vec single{4};
    print_list(single);
    show(single, 4);
}
