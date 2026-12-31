# Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
# Transliterated from main_c.c (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.math import cos, exp, pi


# lcoef[n][i]: coefficient of x^i in the Legendre polynomial of degree n
def lege_coef(N: Int) -> List[List[Float64]]:
    var lcoef = List[List[Float64]]()
    for _ in range(N + 1):
        lcoef.append(List[Float64](length=N + 1, fill=0.0))
    lcoef[0][0] = 1.0
    lcoef[1][1] = 1.0
    for n in range(2, N + 1):
        var d = Float64(n)
        var first = -(d - 1.0) * lcoef[n - 2][0] / d
        lcoef[n][0] = first
        for i in range(1, n + 1):
            var c = ((2.0 * d - 1.0) * lcoef[n - 1][i - 1] - (d - 1.0) * lcoef[n - 2][i]) / d
            lcoef[n][i] = c
    return lcoef^


def lege_eval(lcoef: List[List[Float64]], n: Int, x: Float64) -> Float64:
    var s = lcoef[n][n]
    for i in range(n, 0, -1):
        s = s * x + lcoef[n][i - 1]
    return s


def lege_diff(lcoef: List[List[Float64]], n: Int, x: Float64) -> Float64:
    return Float64(n) * (x * lege_eval(lcoef, n, x) - lege_eval(lcoef, n - 1, x)) / (x * x - 1.0)


# fills lroots and weight with the N roots and weights
def lege_roots(N: Int, mut lroots: List[Float64], mut weight: List[Float64]):
    var lcoef = lege_coef(N)
    for i in range(1, N + 1):
        var x = cos(pi * (Float64(i) - 0.25) / (Float64(N) + 0.5))
        # Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
        while True:
            var x1 = x
            x -= lege_eval(lcoef, N, x) / lege_diff(lcoef, N, x)
            if abs(x - x1) <= 1e-14:
                break
        lroots.append(x)
        var d = lege_diff(lcoef, N, x)
        weight.append(2.0 / ((1.0 - x * x) * d * d))


def exp_f(x: Float64) -> Float64:
    return exp(x)


def lege_inte(f: def(Float64) thin -> Float64, a: Float64, b: Float64, N: Int) -> Float64:
    var lroots = List[Float64]()
    var weight = List[Float64]()
    lege_roots(N, lroots, weight)
    var c1 = (b - a) / 2.0
    var c2 = (b + a) / 2.0
    var sum = 0.0
    for i in range(N):
        sum += weight[i] * f(c1 * lroots[i] + c2)
    return c1 * sum


def main() raises:
    for n in range(3, 10):
        # 8 decimals are 10 significant digits here; String(Float64) prints no trailing zeros
        print(n, " ", round(lege_inte(exp_f, -3.0, 3.0, n) * 1e8) / 1e8)
