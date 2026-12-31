# Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no "%5.3f" formatter, so fixed3 rounds to thousandths and places the point.
from std.complex import ComplexFloat64
from std.math import cos, sin, sqrt
from std.math.constants import pi


def fft(x: List[ComplexFloat64]) -> List[ComplexFloat64]:
    var n = len(x)
    if n <= 1:
        return x.copy()
    var evens = List[ComplexFloat64]()
    var odds = List[ComplexFloat64]()
    for i in range(n // 2):
        evens.append(x[2 * i])
        odds.append(x[2 * i + 1])
    var even = fft(evens)
    var odd = fft(odds)
    var t = List[ComplexFloat64]()
    for k in range(n // 2):
        var angle = -2.0 * pi * Float64(k) / Float64(n)
        t.append(ComplexFloat64(cos(angle), sin(angle)) * odd[k])
    var result = List[ComplexFloat64]()
    for k in range(n // 2):
        result.append(even[k] + t[k])
    for k in range(n // 2):
        result.append(even[k] - t[k])
    return result^


# x >= 0 with three decimals
def fixed3(x: Float64) -> String:
    var n = Int(x * 1000.0 + 0.5)
    var frac = String(n % 1000)
    while frac.byte_length() < 3:
        frac = "0" + frac
    return String(n // 1000) + "." + frac


def main():
    var input: List[Float64] = [1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0]
    var x = List[ComplexFloat64]()
    for v in input:
        x.append(ComplexFloat64(v, 0.0))
    var out = List[String]()
    for f in fft(x):
        out.append(fixed3(sqrt(f.re * f.re + f.im * f.im)))
    print(" ".join(out))
