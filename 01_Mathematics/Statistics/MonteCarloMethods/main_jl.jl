# Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
# A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
using Printf

const M = Int64(2147483647)
const state = Ref(Int64(1))

function coordinate()
    state[] = state[] * 48271 % M
    return 2 * state[] - M
end

function monteπ(n)
    s = count(coordinate() ^ 2 + coordinate() ^ 2 < M ^ 2 for _ in 1:n)
    return 4s / n
end

for n in (10 ^ 3, 10 ^ 6, 10 ^ 7)
    p = monteπ(n)
    @printf("%.7f\n", p)
end
