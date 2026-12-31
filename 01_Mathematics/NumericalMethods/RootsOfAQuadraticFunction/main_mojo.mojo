# Rosetta Code: Roots of a quadratic function - https://rosettacode.org/wiki/Roots_of_a_quadratic_function
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

# Mojo has no "%.14g" formatter, so the D74 rounding (14 significant digits, ties to even) is done by hand: scale by a
# power of ten so 14 digits stay before the point, round half even, scale back; String(Float64) then gives the
# shortest form like Python's repr (1000000000.0, 1e-09).
from std.math import floor, sqrt


def num(x: Float64) -> String:
    if x == 0.0:
        return String(x)
    var a = x if x > 0.0 else -x
    var s = 1.0
    while a * s < 1.0e13:
        s *= 10.0
    while a * s >= 1.0e14:
        s /= 10.0
    var v = a * s
    var n = floor(v)
    var d = v - n
    if d > 0.5 or (d == 0.5 and Int(n) % 2 == 1):
        n += 1.0
    var out = n / s
    return String(out if x > 0.0 else -out)


struct Complex(Copyable, Movable):
    var r: Float64
    var i: Float64

    def __init__(out self, r: Float64, i: Float64):
        self.r = r
        self.i = i

    def to_string(self) -> String:
        if self.i == 0.0:
            return num(self.r)
        elif self.r == 0.0:
            return num(self.i) + "i"
        else:
            return num(self.r) + " + " + num(self.i) + "i"


struct Equation(Copyable, Movable):
    var a: Float64
    var b: Float64
    var c: Float64

    def __init__(out self, a: Float64, b: Float64, c: Float64):
        self.a = a
        self.b = b
        self.c = c

    def to_string(self) -> String:
        return "Equation(" + num(self.a) + ", " + num(self.b) + ", " + num(self.c) + ")"

    # the two roots as text: "X1,2 = ..." for a double root
    def quadratic_roots(self) -> String:
        var a2 = self.a + self.a
        var d = self.b * self.b - 4.0 * self.a * self.c  # discriminant
        if d < 0.0:
            var r = -self.b / a2
            var i = sqrt(-d) / a2
            return "X1 = " + Complex(r, i).to_string() + ", X2 = " + Complex(r, -i).to_string()
        # avoid calculating -b +/- sqrt(d), to avoid any
        # subtractive cancellation when it is near zero.
        var r = (-self.b + sqrt(d)) / a2 if self.b < 0.0 else (-self.b - sqrt(d)) / a2
        var r2 = self.c / (self.a * r)
        if r == r2:
            return "X1,2 = " + num(r)
        return "X1 = " + num(r) + ", X2 = " + num(r2)


def main():
    var equations: List[Equation] = [
        Equation(1.0, 22.0, -1323.0),  # two distinct real roots
        Equation(6.0, -23.0, 20.0),  # with a != 1.0
        Equation(1.0, -1.0e9, 1.0),  # with one root near zero
        Equation(1.0, 2.0, 1.0),  # one real root (double root)
        Equation(1.0, 0.0, 1.0),  # two imaginary roots
        Equation(1.0, 1.0, 1.0),  # two complex roots
    ]
    for eq in equations:
        print(eq.to_string())
        print(eq.quadratic_roots())
