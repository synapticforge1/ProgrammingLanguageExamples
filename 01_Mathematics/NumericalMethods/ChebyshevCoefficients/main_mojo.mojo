# Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
from std.math import cos, floor, pi


# Note (Mojo 1.2.0): format() takes no precision such as {:.10f}, so fixed() writes the decimals by hand.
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


def test_func(x: Float64) -> Float64:
    return cos(x)


def mapper(x: Float64, min_x: Float64, max_x: Float64, min_to: Float64, max_to: Float64) -> Float64:
    return (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to


def cheb_coef(func: def(Float64) thin -> Float64, n: Int, min_val: Float64, max_val: Float64) -> List[Float64]:
    var coef = List[Float64](length=n, fill=0.0)
    for i in range(n):
        # Nodes are calculated on the interval [-1, 1] then mapped to [min, max]
        var node = cos(pi * (Float64(i) + 0.5) / Float64(n))
        var f = func(mapper(node, -1.0, 1.0, min_val, max_val)) * 2.0 / Float64(n)
        for j in range(n):
            coef[j] += f * cos(pi * Float64(j) * (Float64(i) + 0.5) / Float64(n))
    return coef^


def cheb_approx(x: Float64, n: Int, min_val: Float64, max_val: Float64, coef: List[Float64]) -> Float64:
    var x_mapped = mapper(x, min_val, max_val, -1.0, 1.0)
    if n == 0:
        return 0.0
    if n == 1:
        return coef[0] / 2.0

    var p0 = 1.0  # T_0(x)
    var p1 = x_mapped  # T_1(x)
    var res = coef[0] / 2.0 + coef[1] * p1

    var two_x = 2.0 * x_mapped
    for i in range(2, n):
        var p2 = two_x * p1 - p0
        res += coef[i] * p2
        p0 = p1
        p1 = p2
    return res


def main():
    var n = 10
    var min_v = 0.0
    var max_v = 1.0
    var c = cheb_coef(test_func, n, min_v, max_v)

    print("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12")
    for i in range(21):
        var x = mapper(Float64(i), 0.0, 20.0, min_v, max_v)
        var f = test_func(x)
        var approx = cheb_approx(x, n, min_v, max_v, c)
        var check = "yes" if abs(approx - f) < 1e-12 else "no"
        print("\t" + fixed(x, 3) + " \t" + fixed(f, 10) + " \t" + fixed(approx, 10) + " \t" + check)
