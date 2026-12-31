# Rosetta Code: Steffensen's method - https://rosettacode.org/wiki/Steffensen's_method
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


# Note (Mojo 1.2.0): format() takes no precision such as {:.10f}, so fixed() writes the decimals by hand.
def fixed(x: Float64, decimals: Int) -> String:
    var scale = 10**decimals
    var v = Int(round(abs(x) * Float64(scale)))
    var frac = String(v % scale)
    while frac.byte_length() < decimals:
        frac = "0" + frac
    return ("-" if x < 0.0 else "") + String(v // scale) + "." + frac


def aitken(func: def(Float64) thin -> Float64, p0: Float64) -> Float64:
    """Aitken's extrapolation."""
    var p1 = func(p0)
    var p2 = func(p1)
    return p0 - (p1 - p0) ** 2 / (p2 - 2 * p1 + p0)


def steffensen_aitken(
    func: def(Float64) thin -> Float64, pinit: Float64, tol: Float64, maxiter: Int
) -> Optional[Float64]:
    """Steffensen's method using Aitken; None when the tolerance is not met."""
    var p0 = pinit
    var p = aitken(func, p0)
    var iter = 1
    while abs(p - p0) > tol and iter < maxiter:
        p0 = p
        p = aitken(func, p0)
        iter += 1
    # written this way round, a NaN is no answer too
    if abs(p - p0) <= tol:
        return p
    return None


def de_casteljau(c0: Float64, c1: Float64, c2: Float64, t: Float64) -> Float64:
    var s = 1.0 - t
    return s * (s * c0 + t * c1) + t * (s * c1 + t * c2)


def x_convex_left_parabola(t: Float64) -> Float64:
    return de_casteljau(2, -8, 2, t)


def y_convex_right_parabola(t: Float64) -> Float64:
    return de_casteljau(1, 2, 3, t)


def implicit_equation(x: Float64, y: Float64) -> Float64:
    return 5 * x**2 + y - 5


def f(t: Float64) -> Float64:
    return implicit_equation(x_convex_left_parabola(t), y_convex_right_parabola(t)) + t


def main():
    var tol = 0.00000001
    for i in range(11):
        var t0 = Float64(i) * 0.1
        print("t0 = " + fixed(t0, 1) + " : ", end="")
        var answer = steffensen_aitken(f, t0, tol, 1000)
        if not answer:
            print("no answer")
        else:
            var t = answer.value()
            var x = x_convex_left_parabola(t)
            var y = y_convex_right_parabola(t)
            if abs(implicit_equation(x, y)) <= tol:
                print("intersection at (" + fixed(x, 10) + ", " + fixed(y, 10) + ")")
            else:
                print("spurious solution")
