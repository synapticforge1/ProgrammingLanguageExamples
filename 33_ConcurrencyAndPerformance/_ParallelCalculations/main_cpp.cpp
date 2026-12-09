// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for the zig c++ toolchain (std::async instead of the MSVC-only PPL). See ATTRIBUTION.md.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <future>
#include <iostream>
#include <vector>

using u64 = std::uint64_t;

static u64 lowest_factor(u64 n, u64 start = 3) {
    if (n % 2 == 0) return 2;
    u64 search_max = (u64)std::sqrt((double)n) + 1;
    for (u64 i = start; i < search_max; i += 2)
        if (n % i == 0) return i;
    return n;
}

int main() {
    const std::vector<u64> numbers = {
        112272537195293ULL, 112582718962171ULL, 112272537095293ULL,
        115280098190773ULL, 115797840077099ULL, 1099726829285419ULL
    };

    // one asynchronous task per number (std::launch::async = its own thread)
    std::vector<std::future<u64>> tasks;
    for (u64 n : numbers)
        tasks.push_back(std::async(std::launch::async, [n] { return lowest_factor(n); }));

    // collect in input order, so the result never depends on which task finishes first
    std::vector<u64> lowest;
    for (auto &t : tasks) lowest.push_back(t.get());

    std::cout << "For these numbers:\n";
    for (u64 n : numbers) std::cout << n << "\n";

    size_t best = 0;
    for (size_t i = 1; i < numbers.size(); i++)
        if (lowest[i] > lowest[best] || (lowest[i] == lowest[best] && numbers[i] > numbers[best]))
            best = i;

    u64 n = numbers[best], low = lowest[best];
    std::cout << "The one with the largest minimum prime factor is " << n << ":\n";
    std::cout << "All its prime factors in order are: [";
    bool first = true;
    while (n > 1) {
        if (!first) std::cout << ", ";
        first = false;
        std::cout << low;
        n /= low;
        low = lowest_factor(n, std::max<u64>(low, 3));
    }
    std::cout << "]\n";
}
