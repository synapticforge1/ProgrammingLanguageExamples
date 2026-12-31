# Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no "%.14g" formatter and its pow is not exact for powers of ten, so D74 is done by hand: scale by a power of ten
# built by repeated multiplication (exact up to 1e22) so the value has 14 digits before the point, round half to even, then
# place the point and the Python-style exponent (e-06) from the digits.
from std.math import sqrt


def zeros(n: Int) -> String:
    var s = String("")
    for _ in range(n):
        s += "0"
    return s


def fmt(x: Float64) -> String:
    var a = x if x > 0.0 else -x
    var k = 0
    var s = 1.0
    while a * s < 1e13:
        s = s * 10.0
        k += 1
    while a * s >= 1e14:
        s = s / 10.0
        k -= 1
    var v = a * s
    var n = Int(v)
    var d = v - Float64(n)
    if d > 0.5 or (d == 0.5 and n % 2 == 1):
        n += 1
    var e = 13 - k
    var ds = String(n)
    while ds.byte_length() > 1 and ds.endswith("0"):
        var cut = String(ds[byte=0 : ds.byte_length() - 1])
        ds = cut
    var length = ds.byte_length()
    var sign = String("-") if x < 0.0 else String("")
    var ae = -e if e < 0 else e
    if e < -4 or e >= 16:
        var mant = ds
        if length > 1:
            mant = String(ds[byte=0:1]) + "." + String(ds[byte=1:length])
        var es = String("e-") if e < 0 else String("e+")
        if ae < 10:
            es += "0"
        return sign + mant + es + String(ae)
    if e < 0:
        return sign + "0." + zeros(ae - 1) + ds
    if length <= e + 1:
        return sign + ds + zeros(e + 1 - length) + ".0"
    return sign + String(ds[byte=0 : e + 1]) + "." + String(ds[byte = e + 1 : length])


def main():
    var old_phi = 1.0
    var phi = 1.0
    var iters = 0
    var limit = 1e-5
    while True:
        phi = 1.0 + 1.0 / old_phi
        iters += 1
        var diff = phi - old_phi
        if (diff if diff > 0.0 else -diff) <= limit:
            break
        old_phi = phi
    print("Final value of phi : " + fmt(phi))
    var actual_phi = (1.0 + sqrt(5.0)) / 2.0
    print("Number of iterations : " + String(iters))
    print("Error (approx) : " + fmt(phi - actual_phi))
