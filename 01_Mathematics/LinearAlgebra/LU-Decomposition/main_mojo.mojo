# Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no format specs ("{:.5f}" fails), so each value is fixed by hand: round |x| * 10^prec to an Int, then cut it
# into the integer and decimal digits.
from std.math import round


def zeros(r: Int, c: Int) -> List[List[Float64]]:
    var m: List[List[Float64]] = []
    for _ in range(r):
        var row: List[Float64] = []
        for _ in range(c):
            row.append(0.0)
        m.append(row^)
    return m^


def matrix_multiply(a: List[List[Float64]], b: List[List[Float64]]) -> List[List[Float64]]:
    var rows1 = len(a)
    var rows2 = len(b)
    var cols2 = len(b[0])
    var result = zeros(rows1, cols2)
    for i in range(rows1):
        for j in range(cols2):
            for k in range(rows2):
                result[i][j] += a[i][k] * b[k][j]
    return result^


def pivotize(m: List[List[Float64]]) -> List[List[Float64]]:
    var n = len(m)
    var im = zeros(n, n)
    for i in range(n):
        im[i][i] = 1.0
    for i in range(n):
        var max_val = m[i][i]
        var row = i
        for j in range(i, n):
            if m[j][i] > max_val:
                max_val = m[j][i]
                row = j
        if i != row:
            var t = im[i].copy()
            im[i] = im[row].copy()
            im[row] = t^
    return im^


struct LU(Copyable, Movable):
    var l: List[List[Float64]]
    var u: List[List[Float64]]
    var p: List[List[Float64]]

    def __init__(out self, var l: List[List[Float64]], var u: List[List[Float64]], var p: List[List[Float64]]):
        self.l = l^
        self.u = u^
        self.p = p^


def lu(a: List[List[Float64]]) -> LU:
    var n = len(a)
    var l = zeros(n, n)
    var u = zeros(n, n)
    var p = pivotize(a)
    var a2 = matrix_multiply(p, a)

    for j in range(n):
        l[j][j] = 1.0
        for i in range(j + 1):
            var s1: Float64 = 0.0
            for k in range(i):
                s1 += u[k][j] * l[i][k]
            u[i][j] = a2[i][j] - s1
        for i in range(j, n):
            var s2: Float64 = 0.0
            for k in range(j):
                s2 += u[k][j] * l[i][k]
            l[i][j] = (a2[i][j] - s2) / u[j][j]
    return LU(l^, u^, p^)


# one value fixed to prec decimals and right-aligned to width
def fixed(x: Float64, width: Int, prec: Int) -> String:
    var scale = 1
    for _ in range(prec):
        scale *= 10
    var a = x if x >= 0.0 else -x
    var r = Int(round(a * Float64(scale)))
    var s = String(r // scale)
    if prec > 0:
        var frac = String(r % scale)
        while frac.byte_length() < prec:
            frac = "0" + frac
        s = s + "." + frac
    if x < 0.0:
        s = "-" + s
    while s.byte_length() < width:
        s = " " + s
    return s


# the title, then each row as "[ a  b  c ]"
def print_matrix(title: String, m: List[List[Float64]], width: Int, prec: Int):
    print("\n" + title)
    for i in range(len(m)):
        var line = String("[ ")
        for j in range(len(m[i])):
            if j > 0:
                line += "  "
            line += fixed(m[i][j], width, prec)
        print(line + " ]")


def row(*xs: Float64) -> List[Float64]:
    var r: List[Float64] = []
    for x in xs:
        r.append(x)
    return r^


def main():
    var a1: List[List[Float64]] = []
    a1.append(row(1.0, 3.0, 5.0))
    a1.append(row(2.0, 4.0, 7.0))
    a1.append(row(1.0, 1.0, 0.0))
    var r1 = lu(a1)
    print("EXAMPLE 1:-")
    print_matrix("A:", a1, 1, 0)
    print_matrix("L:", r1.l, 7, 5)
    print_matrix("U:", r1.u, 8, 5)
    print_matrix("P:", r1.p, 1, 0)

    var a2: List[List[Float64]] = []
    a2.append(row(11.0, 9.0, 24.0, 2.0))
    a2.append(row(1.0, 5.0, 2.0, 6.0))
    a2.append(row(3.0, 17.0, 18.0, 1.0))
    a2.append(row(2.0, 5.0, 7.0, 1.0))
    var r2 = lu(a2)
    print("\nEXAMPLE 2:-")
    print_matrix("A:", a2, 2, 0)
    print_matrix("L:", r2.l, 7, 5)
    print_matrix("U:", r2.u, 8, 5)
    print_matrix("P:", r2.p, 1, 0)
