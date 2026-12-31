# Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
# A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
const M = 2147483647

mut state = 1
for throws in [1000 1000000 10000000] {
    mut hits = 0
    for _ in 0..<$throws {
        $state = $state * 48271 mod $M
        let x = 2 * $state - $M
        $state = $state * 48271 mod $M
        let y = 2 * $state - $M
        if $x * $x + $y * $y < $M * $M { $hits += 1 }
    }
    # The estimate as an integer count of 1e-7 steps, so that its trailing zeros print too.
    let scaled = 4 * $hits * (10000000 // $throws)
    let decimals = ($scaled mod 10000000 | fill --alignment right --character '0' --width 7)
    print $"($scaled // 10000000).($decimals)"
}
