# Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no "%.14g" or "%f" formatter, so the D74 rounding (14 significant digits, ties to even) and the six decimals of
# the radius are done by hand: scale by a power of ten (built by repeated multiplication, as Mojo's pow is not exact) so
# 14 digits stay before the point, round half even, scale back; String(Float64) then gives the shortest form with ".0" on
# a whole number, like Python's repr.
from std.math import sqrt, floor


def round14(x: Float64) -> Float64:
    if x == 0.0:
        return 0.0
    var a = x if x > 0.0 else -x
    var s = 1.0
    while a * s < 1.0e13:
        s = s * 10.0
    while a * s >= 1.0e14:
        s = s / 10.0
    var v = a * s
    var n = floor(v)
    var d = v - n
    if d > 0.5 or (d == 0.5 and Int(n) % 2 == 1):
        n = n + 1.0
    var out = n / s
    return out if x > 0.0 else -out


def fmt(x: Float64) -> String:
    return String(round14(x))


# a radius (0 <= r < 10) with six decimals, like "%f"
def fixed6(r: Float64) -> String:
    var n = Int(floor(r * 1000000.0 + 0.5))
    var frac = String(n % 1000000)
    while frac.byte_length() < 6:
        frac = "0" + frac
    return String(n // 1000000) + "." + frac


struct Circle(Copyable, Movable):
    var x: Float64
    var y: Float64
    var r: Float64

    def __init__(out self, x: Float64, y: Float64, r: Float64):
        self.x = x
        self.y = y
        self.r = r

    def text(self) -> String:
        return "Circle(x=" + fmt(self.x) + ", y=" + fmt(self.y) + ", r=" + fmt(self.r) + ")"


# the error text ("" when both circles were computed) and the circles (empty on an error)
def circles_from_p1p2r(
    x1: Float64, y1: Float64, x2: Float64, y2: Float64, r: Float64, mut circles: List[Circle]
) -> String:
    if r == 0.0:
        return "radius of zero"
    if x1 == x2 and y1 == y2:
        return "coincident points gives infinite number of Circles"
    # delta x, delta y between points
    var dx = x2 - x1
    var dy = y2 - y1
    # dist between points
    var q = sqrt(dx * dx + dy * dy)
    if q > 2.0 * r:
        return "separation of points > diameter"
    # halfway point
    var x3 = (x1 + x2) / 2.0
    var y3 = (y1 + y2) / 2.0
    # distance along the mirror line
    var d = sqrt(r * r - (q / 2.0) * (q / 2.0))
    var ar = r if r > 0.0 else -r
    circles.append(Circle(x3 - d * dy / q, y3 + d * dx / q, ar))
    circles.append(Circle(x3 + d * dy / q, y3 - d * dx / q, ar))
    return ""


def main():
    var tests: List[List[Float64]] = [
        [0.1234, 0.9876, 0.8765, 0.2345, 2.0],
        [0.0000, 2.0000, 0.0000, 0.0000, 1.0],
        [0.1234, 0.9876, 0.1234, 0.9876, 2.0],
        [0.1234, 0.9876, 0.8765, 0.2345, 0.5],
        [0.1234, 0.9876, 0.1234, 0.9876, 0.0],
    ]
    for t in tests:
        print("Through points:")
        print("  Pt(x=" + fmt(t[0]) + ", y=" + fmt(t[1]) + "),")
        print("  Pt(x=" + fmt(t[2]) + ", y=" + fmt(t[3]) + ")")
        print("  and radius " + fixed6(t[4]))
        print("You can construct the following circles:")
        var circles: List[Circle] = []
        var err = circles_from_p1p2r(t[0], t[1], t[2], t[3], t[4], circles)
        if err != "":
            print("  ERROR: " + err + "\n")
        else:
            print("  " + circles[0].text())
            print("  " + circles[1].text() + "\n")
