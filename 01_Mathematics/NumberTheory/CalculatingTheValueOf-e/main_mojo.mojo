# Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no "%.14g" formatter, so the D74 rounding (14 significant digits, ties to even) is done by hand: scale so
# 14 digits stay before the point (powers of ten by multiplication, as ** is not exact), round half even, scale back;
# String(Float64) then gives the shortest form like Python's repr.
from std.math import floor, e as math_e


def fmt(x: Float64) -> String:
    var s: Float64 = 1.0
    while x * s < 1.0e13:
        s = s * 10.0
    while x * s >= 1.0e14:
        s = s / 10.0
    var v = x * s
    var n = floor(v)
    var d = v - n
    if d > 0.5 or (d == 0.5 and n - 2.0 * floor(n / 2.0) == 1.0):
        n += 1.0
    return String(n / s)


def main():
    # Brother's formula
    var e0: Float64 = 0.0
    var e: Float64 = 2.0
    var n = 0
    var fact: Float64 = 1.0
    while e - e0 > 1e-15:
        e0 = e
        n += 1
        fact *= Float64(2 * n * (2 * n + 1))
        e += (2.0 * Float64(n) + 2.0) / fact
    print("Computed e = " + fmt(e))
    print("Real e = " + fmt(math_e))
