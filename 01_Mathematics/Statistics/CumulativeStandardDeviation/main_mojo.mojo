# Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# A stateful struct whose method takes one number at a time.
from std.math import sqrt, floor


struct SD:
    var sum: Float64
    var sum2: Float64
    var n: Float64

    def __init__(out self):
        self.sum = 0.0
        self.sum2 = 0.0
        self.n = 0.0

    def calculate(mut self, x: Float64) -> Float64:
        self.sum += x
        self.sum2 += x * x
        self.n += 1.0
        return sqrt(self.sum2 / self.n - (self.sum * self.sum) / (self.n * self.n))


# Note (Mojo 1.2): format() takes no precision such as "{:.14g}", so the 14 significant digits (D74) are made by hand: scale
# so the value has 14 digits before the point, round that (an exact tie goes to the even digit), scale back. String() then
# gives the shortest form, with ".0" on a whole number, like Python's repr.
def fmt(x: Float64) -> String:
    if x <= 0.0:
        return String(x)
    var s = 1.0
    while x * s < 1.0e13:
        s *= 10.0
    while x * s >= 1.0e14:
        s /= 10.0
    var v = x * s
    var n = floor(v)
    var d = v - n
    if d > 0.5 or (d == 0.5 and Int(n) % 2 == 1):
        n += 1.0
    return String(n / s)


def main():
    var sd = SD()
    var values: List[Int] = [2, 4, 4, 4, 5, 5, 7, 9]
    for value in values:
        var result = sd.calculate(Float64(value))
        print(value, ", ", fmt(result), sep="")
