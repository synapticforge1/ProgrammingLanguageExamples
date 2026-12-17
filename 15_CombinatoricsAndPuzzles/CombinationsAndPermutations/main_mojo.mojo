# Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.math import floor


def perm(n: Float64, k: Float64) -> Float64:
    var result: Float64 = 1.0
    var i: Float64 = 0.0
    while i < k:
        result *= n - i
        i += 1.0
    return result


def comb(n: Float64, k: Float64) -> Float64:
    return perm(n, k) / perm(k, k)


def main():
    var P: Float64 = 12.0
    var C: Float64 = 60.0
    var j: Float64 = 1.0
    var k: Float64 = 10.0
    while j < P:
        print("P(" + String(P) + "," + String(j) + ") = " + String(Int(floor(perm(P, j)))))
        j += 1.0
    while k < C:
        print("C(" + String(C) + "," + String(k) + ") = " + String(Int(floor(comb(C, k)))))
        k += 10.0
