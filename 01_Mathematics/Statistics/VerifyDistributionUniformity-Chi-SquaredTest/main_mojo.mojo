# Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
# Transliterated from main_c.c (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.math import exp, floor, pi, sqrt


# Note (Mojo 1.2.0): format() takes no precision such as {:.4f}, so fixed() writes the decimals by hand.
# x >= 0 with the given number of decimals (the values here are never exact ties)
def fixed(x: Float64, decimals: Int) -> String:
    var scale = 10**decimals
    var v = Int(floor(x * Float64(scale) + 0.5))
    var frac = String(v % scale)
    while frac.byte_length() < decimals:
        frac = "0" + frac
    return String(v // scale) + "." + frac


def f0(t: Float64, aa1: Float64) -> Float64:
    # Note (Mojo 1.2.0): exp() and ** are right to about 12 digits only (exp(2.0) gives 7.389056098936909, not
    # 7.38905609893065); the 4 printed decimals do not depend on the rest.
    return t**aa1 * exp(-t)


# Numerical integration method
def simpson3_8(f: def(Float64, Float64) thin -> Float64, aa1: Float64, a: Float64, b: Float64, n: Int) -> Float64:
    var h = (b - a) / Float64(n)
    var h1 = h / 3.0
    var total = f(a, aa1) + f(b, aa1)

    for j in range(3 * n - 1, 0, -1):
        var l1 = 3.0 if j % 3 != 0 else 2.0
        total += l1 * f(a + h1 * Float64(j), aa1)
    return h * total / 8.0


comptime A = 12


def gamma_spouge(z: Float64) -> Float64:
    var a = Float64(A)
    var k1_factrl = 1.0
    var accum = sqrt(2.0 * pi)
    for i in range(1, A):
        var k = Float64(i)
        var coef = exp(a - k) * (a - k) ** (k - 0.5) / k1_factrl
        k1_factrl *= -k
        accum += coef / (z + k)
    accum *= exp(-(z + a)) * (z + a) ** (z + 0.5)
    return accum / z


def gamma_incomplete_q(a: Float64, x: Float64) -> Float64:
    var h = 1.5e-2  # approximate integration step size

    # this cuts off the tail of the integration to speed things up
    var aa1 = a - 1
    var y = aa1
    while f0(y, aa1) * (x - y) > 2.0e-8 and y < x:
        y += 0.4
    if y > x:
        y = x

    return 1.0 - simpson3_8(f0, aa1, 0.0, y, Int(y / h)) / gamma_spouge(a)


def chi2_uniform_distance(ds: List[Int]) -> Float64:
    var expected = 0.0
    for d in ds:
        expected += Float64(d)
    expected /= Float64(len(ds))

    var total = 0.0
    for d in ds:
        var x = Float64(d) - expected
        total += x * x
    return total / expected


def chi2_probability(dof: Int, distance: Float64) -> Float64:
    return gamma_incomplete_q(0.5 * Float64(dof), 0.5 * distance)


def chi_is_uniform(dset: List[Int], significance: Float64) -> Bool:
    var dof = len(dset) - 1
    var dist = chi2_uniform_distance(dset)
    return chi2_probability(dof, dist) > significance


def main():
    var dsets: List[List[Int]] = [
        [199809, 200665, 199607, 200270, 199649],
        [522573, 244456, 139979, 71531, 21461],
    ]

    for ds in dsets:
        print("Data set:", String(ds))
        var dist = chi2_uniform_distance(ds)
        var dof = len(ds) - 1
        print("dof: " + String(dof) + " distance: " + fixed(dist, 4))
        var prob = chi2_probability(dof, dist)
        print("probability: " + fixed(prob, 4))
        print("uniform?  " + ("Yes" if chi_is_uniform(ds, 0.05) else "No"))
