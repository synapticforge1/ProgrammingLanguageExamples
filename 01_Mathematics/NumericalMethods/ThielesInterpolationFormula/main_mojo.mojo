# Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
# The inverse is a struct that keeps the table and the top row of rho, because a Mojo closure cannot be returned or stored.
from std.math import cos, floor, sin, tan


# Note (Mojo 1.2.0): format() takes no precision such as {:.10f}, so fixed10() writes the decimals by hand.
# x >= 0 with 10 decimals (the values here are never exact ties)
def fixed10(x: Float64) -> String:
    var scale = 10_000_000_000
    var v = Int(floor(x * Float64(scale) + 0.5))
    var frac = String(v % scale)
    while frac.byte_length() < 10:
        frac = "0" + frac
    return String(v // scale) + "." + frac


struct Thiele(Copyable, Movable):
    var x: List[Float64]
    var y: List[Float64]
    var rho0: List[Float64]

    def __init__(out self, x: List[Float64], y: List[Float64]):
        var n = len(y)
        var rho = List[List[Float64]]()
        for i in range(n):
            rho.append(List[Float64](length=n - i, fill=y[i]))
        for i in range(n - 1):
            rho[i][1] = (x[i] - x[i + 1]) / (rho[i][0] - rho[i + 1][0])
        for i in range(2, n):
            for j in range(n - i):
                rho[j][i] = (x[j] - x[j + i]) / (rho[j][i - 1] - rho[j + 1][i - 1]) + rho[j + 1][i - 2]
        self.x = x.copy()
        self.y = y.copy()
        self.rho0 = rho[0].copy()

    def interpolate(self, xin: Float64) -> Float64:
        var a = 0.0
        for i in range(len(self.rho0) - 1, 1, -1):
            a = (xin - self.x[i - 1]) / (self.rho0[i] - self.rho0[i - 2] + a)
        return self.y[0] + (xin - self.x[0]) / (self.rho0[1] + a)


def main():
    # task 1: build 32 row trig table
    var x_val = List[Float64]()
    var t_sin = List[Float64]()
    var t_cos = List[Float64]()
    var t_tan = List[Float64]()
    for i in range(32):
        var x = Float64(i) * 0.05
        x_val.append(x)
        t_sin.append(sin(x))
        t_cos.append(cos(x))
        t_tan.append(tan(x))

    # task 2: define inverses
    var i_sin = Thiele(t_sin, x_val)
    var i_cos = Thiele(t_cos, x_val)
    var i_tan = Thiele(t_tan, x_val)

    # task 3: demonstrate identities
    print(fixed10(6 * i_sin.interpolate(0.5)))
    print(fixed10(3 * i_cos.interpolate(0.5)))
    print(fixed10(4 * i_tan.interpolate(1.0)))
