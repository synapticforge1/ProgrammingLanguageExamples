# Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no "%6.3f" formatter: fixed3 rounds the value to whole thousandths and places the point.


def fixed3(x: Float64) -> String:
    var n = Int(round(abs(x) * 1000.0))
    var frac = String(n % 1000)
    while frac.byte_length() < 3:
        frac = "0" + frac
    var s = String(n // 1000) + "." + frac
    if x < 0.0 and n > 0:
        s = "-" + s
    while s.byte_length() < 6:
        s = " " + s
    return s


def euler(f: def(Float64, Float64) thin -> Float64, y0: Float64, a: Float64, b: Float64, h: Float64):
    var t = a
    var y = y0
    while t <= b:
        print(fixed3(t), fixed3(y))
        t += h
        y += h * f(t, y)


def newtoncooling(time: Float64, temp: Float64) -> Float64:
    return -0.07 * (temp - 20.0)


def main():
    euler(newtoncooling, 100.0, 0.0, 100.0, 10.0)
