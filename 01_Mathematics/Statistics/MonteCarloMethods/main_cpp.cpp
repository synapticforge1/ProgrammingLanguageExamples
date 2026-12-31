// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
#include <cstddef>
#include <cstdint>
#include <print>

constexpr std::int64_t M = 2147483647;

std::int64_t coordinate() noexcept {
    static std::int64_t state = 1;
    state = state * 48271 % M;
    return 2 * state - M;
}

[[nodiscard]] double monte_carlo_pi(std::size_t samples) noexcept {
    std::size_t hits = 0;
    for (std::size_t i = 0; i < samples; ++i) {
        const std::int64_t x = coordinate(), y = coordinate();
        if (x * x + y * y < M * M) ++hits;
    }
    return 4 * static_cast<double>(hits) / samples;
}

int main() {
    std::println("{:.7f}", monte_carlo_pi(1000));
    std::println("{:.7f}", monte_carlo_pi(1'000'000));
    std::println("{:.7f}", monte_carlo_pi(10'000'000));
}
