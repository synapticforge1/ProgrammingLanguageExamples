# Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
# Transliterated from main_ts.ts (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# main_py.py uses Decimal; Mojo has no decimal type, so this runs the same algorithm as main_ts.ts on Float64.
from std.math import floor


def to_fraction(x: Float64) -> String:
    var tolerance = 0.0
    var h1 = 1.0
    var h2 = 0.0
    var k1 = 0.0
    var k2 = 1.0
    var b = x
    while True:
        var a = floor(b)
        var aux = h1
        h1 = a * h1 + h2
        h2 = aux
        aux = k1
        k1 = a * k1 + k2
        k2 = aux
        b = 1.0 / (b - a)
        var diff = x - h1 / k1
        if diff < 0.0:
            diff = -diff
        if not (diff > x * tolerance):
            break
    return String(Int(h1 + 0.5)) + "/" + String(Int(k1 + 0.5))


def main() raises:
    var floats: List[Float64] = [0.9054054, 0.518518, 0.75]
    for d in floats:
        print(String(d), to_fraction(d))
    var strings: List[String] = ["0.9054054", "0.518518", "0.75"]
    for s in strings:
        print(s, to_fraction(atof(s)))
