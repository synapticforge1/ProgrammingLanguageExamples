# Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
# Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
# Nine decimals (D74): later ones depend on the order of the additions and on the math library.
# Native support: randn_float64 and randn in std.random.
from std.math import cos, floor, log, pi, sin, sqrt


# Note (Mojo 1.2): format() takes no precision such as {:.9f}, so fixed() writes the decimals by hand.
# x >= 0 with the given number of decimals (the values here are never exact ties)
def fixed(x: Float64, decimals: Int) -> String:
    var scale = 1
    for _ in range(decimals):
        scale *= 10
    var v = Int(floor(x * Float64(scale) + 0.5))
    var frac = String(v % scale)
    while frac.byte_length() < decimals:
        frac = "0" + frac
    return String(v // scale) + "." + frac


struct Minstd:
    var state: Int

    def __init__(out self):
        self.state = 1

    # the next uniform value, never 0
    def uniform(mut self) -> Float64:
        self.state = self.state * 48271 % 2147483647
        return Float64(self.state) / 2147483647.0


def normal_values(mean: Float64, stddev: Float64, size: Int) -> List[Float64]:
    var rng = Minstd()
    var data = List[Float64]()
    while len(data) < size:
        var r = stddev * sqrt(-2.0 * log(rng.uniform()))
        var angle = 2.0 * pi * rng.uniform()
        data.append(mean + r * cos(angle))
        if len(data) < size:
            data.append(mean + r * sin(angle))
    return data^


def main():
    var size = 100000
    var data = normal_values(50.0, 4.0, size)

    var total = 0.0
    var min_val = data[0]
    var max_val = data[0]
    for x in data:
        total += x
        min_val = min(min_val, x)
        max_val = max(max_val, x)
    var mn = total / Float64(size)
    var squares = 0.0
    for x in data:
        squares += (x - mn) * (x - mn)
    var sd = sqrt(squares / Float64(size))
    print("Sample mean = " + fixed(mn, 9) + "; Stddev = " + fixed(sd, 9) + "; max = " + fixed(max_val, 9)
        + "; min = " + fixed(min_val, 9) + " for " + String(size) + " values")

    # Histogram calculation
    var bin_count = 50
    var bin_width = (max_val - min_val) / Float64(bin_count)
    var bins = List[Int](length=bin_count, fill=0)
    for value in data:
        var bin_index = min(Int((value - min_val) / bin_width), bin_count - 1)  # the largest value lies on the last edge
        bins[bin_index] += 1

    print("Histogram data:")
    for index in range(bin_count):
        var bin_start = min_val + Float64(index) * bin_width
        var bin_end = bin_start + bin_width
        print("Bin " + String(index + 1) + ": [" + fixed(bin_start, 2) + ", " + fixed(bin_end, 2) + "] Count: " + String(bins[index]))
