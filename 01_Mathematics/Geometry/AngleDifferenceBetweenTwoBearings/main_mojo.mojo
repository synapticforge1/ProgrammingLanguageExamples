# Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no format spec, so the 11 decimals are printed exactly by hand: the fraction is doubled until it is an integer
# m / 2^k and the digits come from Int arithmetic on m, rounding half to even like printf. The fmod is
# r = d - 360 * trunc(d / 360), exact because the quotient is a small integer.
from std.math import floor


def delta_bearing(b1: Float64, b2: Float64) -> Float64:
    var d = b2 - b1
    var r = d - 360.0 * Float64(Int(d / 360.0))
    if r < -180.0:
        r = r + 360.0
    if r >= 180.0:
        r = r - 360.0
    return r


def fmt(x: Float64) -> String:
    var neg = x < 0.0
    var a = -x if neg else x
    var fl = floor(a)
    var frac = a - fl
    var ip = Int(fl)
    var p = 1
    while frac != floor(frac):
        frac = frac * 2.0
        p = p * 2
    var m = Int(frac)
    var fd = 0
    for _ in range(11):
        m = m * 10
        fd = fd * 10 + m // p
        m = m % p
    var twice = m * 2
    if twice > p or (twice == p and fd % 2 == 1):
        fd += 1
        if fd == 100000000000:
            fd = 0
            ip += 1
    var fs = String(fd)
    var text = String("-") if neg else String("")
    text += String(ip) + "." + "0" * (11 - fs.byte_length()) + fs
    return " " * (19 - text.byte_length()) + text


def main():
    var data: List[Float64] = [
        20.0, 45.0, -45.0, 45.0, -85.0, 90.0, -95.0, 90.0, -45.0, 125.0, -45.0, 145.0,
        29.4803, -88.6381, -78.3251, -159.036,
        -70099.74233810938, 29840.67437876723,
        -165313.6666297357, 33693.9894517456,
        1174.8380510598456, -154146.66490124757,
        60175.77306795546, 42213.07192354373,
    ]
    print(".-------- b1 --------.-------- b2 --------.-------- db --------.")
    for i in range(12):
        var b1 = data[2 * i]
        var b2 = data[2 * i + 1]
        print("| " + fmt(b1) + "| " + fmt(b2) + "| " + fmt(delta_bearing(b1, b2)) + "|")
