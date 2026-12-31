# Rosetta Code: Logistic curve fitting in epidemiology - https://rosettacode.org/wiki/Logistic_curve_fitting_in_epidemiology
# Transliterated from main_c.c (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.math import exp

comptime K = 7.8e9
comptime n0 = 27.0


def counts() -> List[Float64]:
    return [
        27, 27, 27, 44, 44, 59, 59, 59, 59, 59, 59, 59, 59, 60, 60,
        61, 61, 66, 83, 219, 239, 392, 534, 631, 897, 1350, 2023, 2820,
        4587, 6067, 7823, 9826, 11946, 14554, 17372, 20615, 24522, 28273,
        31491, 34933, 37552, 40540, 43105, 45177, 60328, 64543, 67103,
        69265, 71332, 73327, 75191, 75723, 76719, 77804, 78812, 79339,
        80132, 80995, 82101, 83365, 85203, 87024, 89068, 90664, 93077,
        95316, 98172, 102133, 105824, 109695, 114232, 118610, 125497,
        133852, 143227, 151367, 167418, 180096, 194836, 213150, 242364,
        271106, 305117, 338133, 377918, 416845, 468049, 527767, 591704,
        656866, 715353, 777796, 851308, 928436, 1000249, 1082054, 1174652,
    ]


def f(actual: List[Float64], r: Float64) -> Float64:
    var sq = 0.0
    for i in range(len(actual)):
        var eri = exp(r * Float64(i))
        var guess = (n0 * eri) / (1.0 + n0 * (eri - 1.0) / K)
        var diff = guess - actual[i]
        sq += diff * diff
    return sq


def solve(
    fn_: def(List[Float64], Float64) thin -> Float64, actual: List[Float64], start: Float64 = 0.5, epsilon: Float64 = 0.0
) -> Float64:
    var guess = start
    var delta = guess if guess != 0.0 else 1.0
    var f0 = fn_(actual, guess)
    var factor = 2.0
    while delta > epsilon and guess != guess - delta:
        var nf = fn_(actual, guess - delta)
        if nf < f0:
            f0 = nf
            guess -= delta
        else:
            nf = fn_(actual, guess + delta)
            if nf < f0:
                f0 = nf
                guess += delta
            else:
                factor = 0.5
        delta *= factor
    return guess


# the variance of the residuals, f(r) / (len - 1), divided by the sum of the squared slopes d guess / d r
def covariance(actual: List[Float64], r: Float64) -> Float64:
    var slopes = 0.0
    for i in range(len(actual)):
        var eri = exp(r * Float64(i))
        var denom = 1.0 + n0 * (eri - 1.0) / K
        var slope = n0 * Float64(i) * eri * (1.0 - n0 / K) / (denom * denom)
        slopes += slope * slope
    return f(actual, r) / Float64(len(actual) - 1) / slopes


# Note (Mojo 1.2): format() takes no precision such as {:.8f} or {:.3e}, so fixed and exponential round to a whole
# number of last digits and place the point.
# x >= 0 with the given number of decimals
def fixed(x: Float64, decimals: Int) -> String:
    var unit = 10**decimals
    var n = Int(round(x * Float64(unit)))
    var digits = String(n % unit)
    while digits.byte_length() < decimals:
        digits = "0" + digits
    return String(n // unit) + "." + digits


# "%.3e" of 0 < x < 1
def exponential(x: Float64) -> String:
    var m = x
    var e = 0
    while m < 1.0:
        m *= 10.0
        e += 1
    return fixed(m, 3) + "e-" + ("0" if e < 10 else "") + String(e)


def main():
    var actual = counts()
    var r = solve(f, actual)
    var R0 = exp(12.0 * r)
    print(
        "The r for the world Covid-19 data is: [" + fixed(r, 8) + "] , with covariance of [["
        + exponential(covariance(actual, r)) + "]]"
    )
    print("The calculated R0 is then [" + fixed(R0, 7) + "]")
