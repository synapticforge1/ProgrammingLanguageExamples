# Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
# A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.


comptime m = 2147483647


struct Minstd:
    var state: Int

    def __init__(out self):
        self.state = 1

    def coordinate(mut self) -> Int:
        self.state = self.state * 48271 % m
        return 2 * self.state - m


def fixed7(hits: Int, throws: Int) -> String:
    # Mojo has no format like %.7f: print the estimate as a count of 1e-7 steps.
    var scaled = 4 * hits * (10000000 // throws)
    var decimals = String(scaled % 10000000)
    return String(scaled // 10000000) + "." + "0" * (7 - decimals.byte_length()) + decimals


def main():
    var r = Minstd()
    for throws in [1000, 1000000, 10000000]:
        var hits = 0
        for _ in range(throws):
            var x = r.coordinate()
            var y = r.coordinate()
            if x * x + y * y < m * m:
                hits += 1
        print(fixed7(hits, throws))
