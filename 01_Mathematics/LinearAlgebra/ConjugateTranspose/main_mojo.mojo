# Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no "%g" formatter, so fmt_g writes C's "%g" (6 significant digits) by hand for the values here: String(Float64)
# shows a negative zero as "-0.0", and the power of ten is built by repeated multiplication (** is not exact for it).
from std.math import sqrt


struct Cx(Copyable, Movable):
    var re: Float64
    var im: Float64

    def __init__(out self, re: Float64, im: Float64):
        self.re = re
        self.im = im

    def conjugate(self) -> Cx:
        return Cx(self.re, -self.im)

    def plus(self, b: Cx) -> Cx:
        return Cx(self.re + b.re, self.im + b.im)

    def times(self, b: Cx) -> Cx:
        return Cx(self.re * b.re - self.im * b.im, self.re * b.im + self.im * b.re)


def conjugate_transpose(m: List[List[Cx]]) -> List[List[Cx]]:
    var r: List[List[Cx]] = []
    for i in range(len(m[0])):
        var row: List[Cx] = []
        for j in range(len(m)):
            row.append(m[j][i].conjugate())
        r.append(row^)
    return r^


def mmul(ma: List[List[Cx]], mb: List[List[Cx]]) -> List[List[Cx]]:
    var r: List[List[Cx]] = []
    for i in range(len(ma)):
        var row: List[Cx] = []
        for j in range(len(mb[0])):
            var s = Cx(0.0, 0.0)
            for k in range(len(mb)):
                s = s.plus(ma[i][k].times(mb[k][j]))
            row.append(s^)
        r.append(row^)
    return r^


def mi(size: Int) -> List[List[Cx]]:
    var r: List[List[Cx]] = []
    for i in range(size):
        var row: List[Cx] = []
        for j in range(size):
            row.append(Cx(1.0 if i == j else 0.0, 0.0))
        r.append(row^)
    return r^


def is_equal(a: List[List[Cx]], b: List[List[Cx]]) -> Bool:
    if len(a) != len(b) or len(a[0]) != len(b[0]):
        return False
    for i in range(len(a)):
        for j in range(len(a[0])):
            if not (abs(a[i][j].re - b[i][j].re) < 1e-14 and abs(a[i][j].im - b[i][j].im) < 1e-14):
                return False
    return True


def is_hermitian(m: List[List[Cx]], ct: List[List[Cx]]) -> Bool:
    return is_equal(m, ct)


def is_normal(m: List[List[Cx]], ct: List[List[Cx]]) -> Bool:
    return is_equal(mmul(m, ct), mmul(ct, m))


def is_unitary(m: List[List[Cx]], ct: List[List[Cx]]) -> Bool:
    var mct = mmul(m, ct)
    var ctm = mmul(ct, m)
    return is_equal(mct, ctm) and is_equal(mct, mi(len(mct)))


def yn(b: Bool) -> String:
    return "True" if b else "False"


def fmt_g(x: Float64, plus: Bool) -> String:
    var neg = String(x).startswith("-")
    var sign = String("")
    if neg:
        sign = "-"
    elif plus:
        sign = "+"
    var a = -x if x < 0.0 else x
    if a == 0.0:
        return sign + "0"
    var t = a
    var e = 0
    while t >= 10.0:
        t /= 10.0
        e += 1
    while t < 1.0:
        t *= 10.0
        e -= 1
    var decimals = 5 - e
    if decimals < 0:
        decimals = 0
    var p = 1.0
    for _ in range(decimals):
        p *= 10.0
    var s = String(Int(round(a * p)))
    while s.byte_length() < decimals + 1:
        s = "0" + s
    var body = s.copy()
    if decimals > 0:
        var cut = s.byte_length() - decimals
        body = String(s[byte=0:cut]) + "." + String(s[byte=cut:s.byte_length()])
        var end = body.byte_length()
        while body[byte = end - 1 : end] == "0":
            end -= 1
        if body[byte = end - 1 : end] == ".":
            end -= 1
        var trimmed = String(body[byte=0:end])
        body = trimmed^
    return sign + body


def printm(comment: String, m: List[List[Cx]]):
    print(comment)
    var fields: List[List[String]] = []
    var width = 0
    for row in m:
        var line: List[String] = []
        for c in row:
            var f = fmt_g(c.re, False) + fmt_g(c.im, True) + "j"
            if f.byte_length() > width:
                width = f.byte_length()
            line.append(f^)
        fields.append(line^)
    for line in fields:
        var out = String("")
        for j in range(len(line)):
            if j > 0:
                out += ", "
            for _ in range(width - line[j].byte_length()):
                out += " "
            out += line[j]
        print(out)


def main():
    var x = sqrt(2.0) / 2.0
    var matrices: List[List[List[Cx]]] = []

    var m1: List[List[Cx]] = []
    m1.append([Cx(3.0, 0.0), Cx(2.0, 1.0)])
    m1.append([Cx(2.0, -1.0), Cx(1.0, 0.0)])
    matrices.append(m1^)

    var m2: List[List[Cx]] = []
    m2.append([Cx(1.0, 0.0), Cx(1.0, 0.0), Cx(0.0, 0.0)])
    m2.append([Cx(0.0, 0.0), Cx(1.0, 0.0), Cx(1.0, 0.0)])
    m2.append([Cx(1.0, 0.0), Cx(0.0, 0.0), Cx(1.0, 0.0)])
    matrices.append(m2^)

    var m3: List[List[Cx]] = []
    m3.append([Cx(x, 0.0), Cx(x, 0.0), Cx(0.0, 0.0)])
    m3.append([Cx(0.0, -x), Cx(0.0, x), Cx(0.0, 0.0)])
    m3.append([Cx(0.0, 0.0), Cx(0.0, 0.0), Cx(0.0, 1.0)])
    matrices.append(m3^)

    for matrix in matrices:
        print("")
        printm("Matrix:", matrix)
        var ct = conjugate_transpose(matrix)
        printm("Its conjugate transpose:", ct)
        print("Hermitian? " + yn(is_hermitian(matrix, ct)) + ".")
        print("Normal?    " + yn(is_normal(matrix, ct)) + ".")
        print("Unitary?   " + yn(is_unitary(matrix, ct)) + ".")
