# Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Prints the lines of main_py.py; the "relative error" is the absolute one: y minus the exact solution.
# Mojo has no "%10.5f" or "%+12.4e" formatter: fixed and exponential round to a whole number of last digits and place the point.
from std.math import sqrt


def pad(s: String, width: Int, c: String) -> String:
    var r = s
    while r.byte_length() < width:
        r = c + r
    return r


# x >= 0 with the given number of decimals
def fixed(x: Float64, decimals: Int) -> String:
    var unit = 10**decimals
    var n = Int(round(x * Float64(unit)))
    return String(n // unit) + "." + pad(String(n % unit), decimals, "0")


# "%+.4e"
def exponential(x: Float64) -> String:
    var m = abs(x)
    var e = 0
    while m != 0.0 and m < 1.0:
        m *= 10.0
        e -= 1
    while m >= 10.0:
        m /= 10.0
        e += 1
    var digits = fixed(m, 4)
    if digits == "10.0000":  # 9.99999 rounds up
        digits = "1.0000"
        e += 1
    var sign = "-" if x < 0.0 else "+"
    var e_sign = "-" if e < 0 else "+"
    return String(sign) + digits + "e" + String(e_sign) + pad(String(abs(e)), 2, "0")


def rk4(
    f: def(Float64, Float64) thin -> Float64, x0: Float64, y0: Float64, x1: Float64, n: Int
) -> Tuple[List[Float64], List[Float64]]:
    var vx = List[Float64](length=n + 1, fill=0.0)
    var vy = List[Float64](length=n + 1, fill=0.0)
    var h = (x1 - x0) / Float64(n)
    var x = x0
    var y = y0
    vx[0] = x
    vy[0] = y

    for i in range(1, n + 1):
        var k1 = h * f(x, y)
        var k2 = h * f(x + 0.5 * h, y + 0.5 * k1)
        var k3 = h * f(x + 0.5 * h, y + 0.5 * k2)
        var k4 = h * f(x + h, y + k3)
        x = x0 + Float64(i) * h
        y = y + (k1 + k2 + k2 + k3 + k3 + k4) / 6.0
        vx[i] = x
        vy[i] = y
    return (vx^, vy^)


def f(x: Float64, y: Float64) -> Float64:
    return x * sqrt(y)


def main():
    var points = rk4(f, 0.0, 1.0, 10.0, 100)

    for i in range(0, 101, 10):
        var x = points[0][i]
        var y = points[1][i]
        var relative_error = y - (4.0 + x * x) ** 2 / 16.0
        print(
            "y(" + pad(fixed(x, 1), 4, " ") + ") =" + pad(fixed(y, 5), 10, " ")
            + " (relative error:" + pad(exponential(relative_error), 12, " ") + ")"
        )
