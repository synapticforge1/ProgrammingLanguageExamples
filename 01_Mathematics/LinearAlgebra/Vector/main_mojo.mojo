# Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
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
# shortest form with ".0" on a whole number, like Python's repr. Powers of ten are built by repeated multiplication,
# because Float64 `**` is not exact for them in Mojo 1.2.
from std.math import atan, cos, sin, sqrt, floor, log10


def pow10(n: Int) -> Float64:
    var r = 1.0
    for _ in range(n):
        r = r * 10.0
    return r


def round14(x: Float64) -> Float64:
    var a = x if x > 0.0 else -x
    var e = Int(floor(log10(a)))
    var p = 13 - e  # power of ten that leaves 14 digits before the point
    var s: Float64
    if p >= 0:
        s = a * pow10(p)
    else:
        s = a / pow10(-p)
    var fl = floor(s)
    var d = s - fl
    var r = fl
    if d > 0.5 or (d == 0.5 and Int(fl) % 2 == 1):
        r = fl + 1.0
    var out = r / pow10(p) if p >= 0 else r * pow10(-p)
    return out if x > 0.0 else -out


def fmt(x: Float64) -> String:
    return String(round14(x))


def hypotenuse(leg: Float64, other_leg: Float64) -> Float64:
    return sqrt(leg * leg + other_leg * other_leg)


struct Vector(Copyable, Movable):
    var slope: Float64
    var length: Float64

    def __init__(out self, slope: Float64, length: Float64):
        self.slope = slope
        self.length = length

    def angle(self) -> Float64:
        return atan(self.slope)

    def x(self) -> Float64:
        return self.length * sin(self.angle())

    def y(self) -> Float64:
        return self.length * cos(self.angle())

    def add(self, other: Vector) -> Vector:
        var new_x = self.x() + other.x()
        var new_y = self.y() + other.y()
        return Vector(new_y / new_x, hypotenuse(new_x, new_y))

    def neg(self) -> Vector:
        return Vector(self.slope, -self.length)

    def sub(self, other: Vector) -> Vector:
        return self.add(other.neg())

    def mul(self, scalar: Float64) -> Vector:
        return Vector(self.slope, self.length * scalar)

    def div(self, scalar: Float64) -> Vector:
        return self.mul(1.0 / scalar)

    def text(self) -> String:
        return "Vector(slope=" + fmt(self.slope) + ", length=" + fmt(self.length) + ")"


def main():
    var v1 = Vector(1.0, 1.0)

    print("Pretty print:")
    print(v1.text())
    print()

    print("Addition:")
    var v2 = v1.add(v1)
    print(v2.text())
    print()

    print("Subtraction:")
    print(v2.sub(v1).text())
    print()

    print("Multiplication:")
    print(v1.mul(2.0).text())
    print()

    print("Division:")
    print(v2.div(2.0).text())
