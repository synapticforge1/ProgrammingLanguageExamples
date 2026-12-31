# Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
from std.math import round

comptime MathFunction = def(Float64) thin -> Float64
comptime IntegrationMethod = def(MathFunction, Float64, Float64) thin -> Float64


def left_rect(f: MathFunction, x: Float64, h: Float64) -> Float64:
    return f(x)


def mid_rect(f: MathFunction, x: Float64, h: Float64) -> Float64:
    return f(x + h / 2)


def right_rect(f: MathFunction, x: Float64, h: Float64) -> Float64:
    return f(x + h)


def trapezium(f: MathFunction, x: Float64, h: Float64) -> Float64:
    return (f(x) + f(x + h)) / 2.0


def simpson(f: MathFunction, x: Float64, h: Float64) -> Float64:
    return (f(x) + 4 * f(x + h / 2) + f(x + h)) / 6.0


def cube(x: Float64) -> Float64:
    return x**3


def reciprocal(x: Float64) -> Float64:
    return 1 / x


def identity(x: Float64) -> Float64:
    return x


def integrate(f: MathFunction, a: Float64, b: Float64, steps: Int, meth: IntegrationMethod) -> Float64:
    var h = (b - a) / Float64(steps)
    var total = 0.0
    for i in range(steps):
        total += meth(f, a + Float64(i) * h, h)
    return h * total


# Note (Mojo 1.2): there is no format spec such as {:.7f}, so the 7 decimals are written from a scaled integer (x >= 0).
def fixed7(x: Float64) -> String:
    var n = Int(round(x * 1.0e7))
    var frac = String(n % 10000000)
    while frac.byte_length() < 7:
        frac = "0" + frac
    return String(n // 10000000) + "." + frac


def report(func_name: String, f: MathFunction, a: Float64, b: Float64, steps: Int):
    for note in ["steps", "steps and fractions"]:
        for r in range(5):
            var name: String
            var result: Float64
            if r == 0:
                name = "leftRect"
                result = integrate(f, a, b, steps, left_rect)
            elif r == 1:
                name = "midRect"
                result = integrate(f, a, b, steps, mid_rect)
            elif r == 2:
                name = "rightRect"
                result = integrate(f, a, b, steps, right_rect)
            elif r == 3:
                name = "trapezium"
                result = integrate(f, a, b, steps, trapezium)
            else:
                name = "simpson"
                result = integrate(f, a, b, steps, simpson)
            print(func_name, "integrated using", name)
            print("  from ", a, " to ", b, " (", steps, " ", note, ") = ", fixed7(result), sep="")


def main():
    report("cube", cube, 0.0, 1.0, 100)
    report("reciprocal", reciprocal, 1.0, 100.0, 1000)
    report("identity", identity, 0.0, 5000.0, 5_000_000)
    report("identity", identity, 0.0, 6000.0, 6_000_000)
