# Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no "%.14g" formatter, so the D74 rounding (14 significant digits, ties to even) is done by hand: scale by a
# power of ten so 14 digits stay before the point, round half even, scale back; String(Float64) then gives the
# shortest form with ".0" on a whole number, like Python's repr.
# Mojo 1.2 pow is not correctly rounded (about 2e-12 off here), so the exponents 2 and 0.5 use x * x and sqrt.
from std.math import sqrt, floor, pow


def round14(x: Float64) -> Float64:
    # the scale is built by repeated multiplication (exact below 1e22): Mojo's ** is not exact for powers of ten
    var a = x if x > 0.0 else -x
    var s = 1.0
    while a * s < 1.0e13:
        s *= 10.0
    while a * s >= 1.0e14:
        s /= 10.0
    var v = a * s
    var fl = floor(v)
    var d = v - fl
    var r = fl
    if d > 0.5 or (d == 0.5 and Int(fl) % 2 == 1):
        r = fl + 1.0
    var out = r / s
    return out if x > 0.0 else -out


def fmt(x: Float64) -> String:
    return String(round14(x))


# An uncertain number: a value with a one-sigma error (delta). The "_c" methods take a plain number.
struct Imprecise(Copyable, Movable):
    var value: Float64
    var delta: Float64

    def __init__(out self, value: Float64, delta: Float64):
        self.value = value
        self.delta = delta if delta >= 0.0 else -delta

    def reciprocal(self) -> Self:
        return Self(1.0 / self.value, self.delta / (self.value * self.value))

    def neg(self) -> Self:
        return Self(-self.value, self.delta)

    def add(self, other: Self) -> Self:
        return Self(self.value + other.value, sqrt(self.delta * self.delta + other.delta * other.delta))

    def add_c(self, c: Float64) -> Self:
        return Self(self.value + c, self.delta)

    def sub(self, other: Self) -> Self:
        return self.add(other.neg())

    def sub_c(self, c: Float64) -> Self:
        return self.add_c(-c)

    def mul(self, other: Self) -> Self:
        var f = self.value * other.value
        var p = self.delta / self.value
        var q = other.delta / other.value
        return Self(f, f * sqrt(p * p + q * q))

    def mul_c(self, c: Float64) -> Self:
        return Self(self.value * c, self.delta * c)

    def div(self, other: Self) -> Self:
        return self.mul(other.reciprocal())

    def div_c(self, c: Float64) -> Self:
        return Self(self.value / c, self.delta / c)

    def pow(self, c: Float64) -> Self:
        # Mojo 1.2 pow is not correctly rounded (about 2e-12 off here), so the exponents the task uses are exact: 2 and 0.5
        var f: Float64
        if c == 2.0:
            f = self.value * self.value
        elif c == 0.5:
            f = sqrt(self.value)
        else:
            f = pow(self.value, c)
        return Self(f, f * c * (self.delta / self.value))

    # each value rounded to 14 significant digits (D74): the last digits of the full values depend on the math library
    def str(self) -> String:
        return "I(value=" + fmt(self.value) + ", delta=" + fmt(self.delta) + ")"


def distance(x1: Imprecise, y1: Imprecise, x2: Imprecise, y2: Imprecise) -> Imprecise:
    var dx = x1.sub(x2)
    var dy = y1.sub(y2)
    return dx.pow(2.0).add(dy.pow(2.0)).pow(0.5)


def main():
    var x1 = Imprecise(100.0, 1.1)
    var x2 = Imprecise(200.0, 2.2)
    var y1 = Imprecise(50.0, 1.2)
    var y2 = Imprecise(100.0, 2.3)

    print("Distance between points")
    print("  p1: (" + x1.str() + ", " + y1.str() + ")")
    print("  and p2: (" + x2.str() + ", " + y2.str() + ")")
    print("  = " + distance(x1, y1, x2, y2).str())
