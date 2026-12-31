# Rosetta Code: Roots of unity - https://rosettacode.org/wiki/Roots_of_unity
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
# shortest form with ".0" on a whole number, like Python's repr.
from std.math import cos, sin, floor, log10, pi


def round14(x: Float64) -> Float64:
    var a = x if x > 0.0 else -x
    var e = Int(floor(log10(a)))
    var p = 13 - e  # power of ten that leaves 14 digits before the point
    var s: Float64
    if p >= 0:
        s = a * (10.0 ** Float64(p))
    else:
        s = a / (10.0 ** Float64(-p))
    var fl = floor(s)
    var d = s - fl
    var r = fl
    if d > 0.5 or (d == 0.5 and Int(fl) % 2 == 1):
        r = fl + 1.0
    var out = r / (10.0 ** Float64(p)) if p >= 0 else r * (10.0 ** Float64(-p))
    return out if x > 0.0 else -out


def fmt(x: Float64) -> String:
    return String(round14(x))


struct Complex(Copyable, Movable):
    var r: Float64
    var i: Float64

    def __init__(out self, r: Float64, i: Float64):
        self.r = r
        self.i = i

    def text(self) -> String:
        if self.i == 0.0:
            return fmt(self.r)
        elif self.r == 0.0:
            return fmt(self.i) + "i"
        else:
            return fmt(self.r) + " + " + fmt(self.i) + "i"


def unity_roots(n: Int) -> List[Complex]:
    var result: List[Complex] = []
    for k in range(1, n):
        var a = Float64(k * 2) * pi / Float64(n)
        var r = cos(a)
        var i = sin(a)
        if abs(r) < 1e-6:
            r = 0.0
        if abs(i) < 1e-6:
            i = 0.0
        result.append(Complex(r, i))
    return result^


def main():
    for n in range(1, 6):
        var parts: List[String] = ["1"]
        for c in unity_roots(n):
            parts.append(c.text())
        print("[" + ", ".join(parts) + "]")
