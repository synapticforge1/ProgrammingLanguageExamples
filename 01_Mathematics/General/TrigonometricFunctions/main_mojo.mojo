# Rosetta Code: Trigonometric functions - https://rosettacode.org/wiki/Trigonometric_functions
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no "%.14g" formatter, so the D74 rounding (14 significant digits, ties to even) is done by hand: scale by a power
# of ten so 14 digits stay before the point, round half even, scale back; String(Float64) then prints the shortest form
# and a trailing ".0" is dropped.
from std.math import sin, cos, tan, asin, acos, atan, log10, floor
from std.math.constants import pi

def round14(x: Float64) -> Float64:
    if x == 0.0:
        return x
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

def g14(x: Float64) -> String:
    var s = String(round14(x))
    if s.endswith(".0"):
        return String(s[byte=0 : s.byte_length() - 2])
    return s

def radians(d: Float64) -> Float64:
    return d * (pi / 180.0)

def degrees(r: Float64) -> Float64:
    return r * (180.0 / pi)

def main():
    var rad = pi / 4.0
    var deg = 45.0
    print("Sine:", g14(sin(rad)), g14(sin(radians(deg))))
    print("Cosine:", g14(cos(rad)), g14(cos(radians(deg))))
    print("Tangent:", g14(tan(rad)), g14(tan(radians(deg))))
    var arcsine = asin(sin(rad))
    print("Arcsine:", g14(arcsine), g14(degrees(arcsine)))
    var arccosine = acos(cos(rad))
    print("Arccosine:", g14(arccosine), g14(degrees(arccosine)))
    var arctangent = atan(tan(rad))
    print("Arctangent:", g14(arctangent), g14(degrees(arctangent)))
