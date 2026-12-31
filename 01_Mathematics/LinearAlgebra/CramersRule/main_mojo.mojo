# Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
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
# shortest form with ".0" on a whole number, like Python's repr. Johnson-Trotter is a struct because a nested def cannot recurse.
from std.math import floor


def round14(x: Float64) -> Float64:
    # the scale is built by repeated multiplication (exact below 1e22): Mojo's ** is not exact for powers of ten
    var a = x if x > 0.0 else -x
    var s = 1.0
    while a * s < 1.0e13:
        s *= 10.0
    while a * s >= 1.0e14:
        s /= 10.0
    var v = a * s
    var fl = floor(v)
    var d = v - fl
    var r = fl
    if d > 0.5 or (d == 0.5 and Int(fl) % 2 == 1):
        r = fl + 1.0
    var out = r / s
    return out if x > 0.0 else -out


def fmt(x: Float64) -> String:
    return String(round14(x))


struct Perms(Copyable, Movable):
    var n: Int
    var p: List[Int]  # permutation
    var q: List[Int]  # inverse permutation
    var d: List[Int]  # direction = 1 or -1
    var sign: Int
    var perms: List[List[Int]]
    var signs: List[Int]

    def __init__(out self, n: Int):
        self.n = n
        self.p = List[Int]()
        self.q = List[Int]()
        self.d = List[Int]()
        for i in range(n):
            self.p.append(i)
            self.q.append(i)
            self.d.append(-1)
        self.sign = 1
        self.perms = List[List[Int]]()
        self.signs = List[Int]()

    def permute(mut self, k: Int):
        if k >= self.n:
            self.perms.append(self.p.copy())
            self.signs.append(self.sign)
            self.sign *= -1
            return
        self.permute(k + 1)
        for _ in range(k):
            var qk = self.q[k]
            var idx = qk + self.d[k]
            var z = self.p[idx]
            self.p[qk] = z
            self.p[idx] = k
            self.q[z] = qk
            self.q[k] = idx
            self.permute(k + 1)
        self.d[k] *= -1


def determinant(m: List[List[Float64]]) -> Float64:
    var jt = Perms(len(m))
    jt.permute(0)
    var sum = 0.0
    for i in range(len(jt.perms)):
        var prod = 1.0
        for j in range(len(jt.perms[i])):
            prod *= m[j][jt.perms[i][j]]
        sum += Float64(jt.signs[i]) * prod
    return sum


def cramer(m: List[List[Float64]], d: List[Float64]) -> List[Float64]:
    var divisor = determinant(m)
    var n = len(m)
    var v = List[Float64]()
    for i in range(n):
        var num = List[List[Float64]]()
        for j in range(n):
            num.append(m[j].copy())
            num[j][i] = d[j]
        v.append(determinant(num) / divisor)
    return v^


def main():
    var m: List[List[Float64]] = [
        [2.0, -1.0, 5.0, 1.0],
        [3.0, 2.0, 2.0, -6.0],
        [1.0, 3.0, 3.0, -1.0],
        [5.0, -2.0, -3.0, 3.0],
    ]
    var d: List[Float64] = [-3.0, -32.0, -47.0, 49.0]
    var r = cramer(m, d)
    print("w = " + fmt(r[0]) + ", x = " + fmt(r[1]) + ", y = " + fmt(r[2]) + ", z = " + fmt(r[3]))
