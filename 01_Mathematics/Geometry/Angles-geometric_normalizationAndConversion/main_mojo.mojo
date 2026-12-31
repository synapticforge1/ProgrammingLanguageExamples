# Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo cannot hold a list of functions here, so normalization and conversion are chosen by unit number (0 degrees, 1 gradians, 2 mils, 3 radians).

comptime pi = 3.141592653589793


def normalize(angle: Float64, n: Float64) -> Float64:
    var a = angle
    while a <= -n:
        a += n
    while a >= n:
        a -= n
    return a


def normal(unit: Int, a: Float64) -> Float64:
    if unit == 0:
        return normalize(a, 360.0)
    if unit == 1:
        return normalize(a, 400.0)
    if unit == 2:
        return normalize(a, 6400.0)
    return normalize(a, 2.0 * pi)


def convert(src: Int, dst: Int, a: Float64) -> Float64:
    if src == dst:
        return a
    if src == 0:
        if dst == 1:
            return a * 10.0 / 9.0
        if dst == 2:
            return a * 160.0 / 9.0
        return a * pi / 180.0
    if src == 1:
        if dst == 0:
            return a * 9.0 / 10.0
        if dst == 2:
            return a * 16.0
        return a * pi / 200.0
    if src == 2:
        if dst == 0:
            return a * 9.0 / 160.0
        if dst == 1:
            return a / 16.0
        return a * pi / 3200.0
    if dst == 0:
        return a * 180.0 / pi
    if dst == 1:
        return a * 200.0 / pi
    return a * 3200.0 / pi


# Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
# double, its exact error e comes from Dekker's two-product (no fma needed).
def fmt(x: Float64) -> String:
    var a = x
    if x < 0.0:
        a = -x
    var p = a * 10000.0
    var c = 134217729.0 * a
    var ah = c - (c - a)
    var al = a - ah
    var e = (ah * 10000.0 - p) + al * 10000.0
    var n = Int(p)
    var t = (p - Float64(n)) - 0.5
    if t > 0.0 or (t == 0.0 and e > 0.0):
        n += 1
    elif t == 0.0 and e == 0.0 and n % 2 == 1:
        n += 1
    var digits = String(10000 + n % 10000)
    var len = 4
    while len > 1 and digits.as_bytes()[len] == 48:
        len -= 1
    var frac = String(digits[byte = 1 : len + 1])
    var sign = String("")
    if x < 0.0:
        sign = String("-")
    return sign + String(n // 10000) + "." + frac


def pad(s: String) -> String:
    var out = s
    var k = s.byte_length()
    while k < 16:
        out += " "
        k += 1
    return out


def main():
    var angles: List[Float64] = [-2.0, -1.0, 0.0, 1.0, 2.0, 6.2831853, 16.0, 57.2957795, 359.0, 399.0, 6399.0, 1000000.0]
    var names: List[String] = ["Degrees", "Gradians", "Mils", "Radians"]
    print(pad("Angle") + pad("Normalized") + pad("Unit") + pad("Degrees") + pad("Gradians") + pad("Mils") + "Radians")
    for angle in angles:
        for i in range(4):
            var n = normal(i, angle)
            var line = pad(fmt(angle)) + pad(fmt(n)) + pad(names[i])
            for j in range(4):
                var s = fmt(convert(i, j, n))
                if j < 3:
                    line += pad(s)
                else:
                    line += s
            print(line)
