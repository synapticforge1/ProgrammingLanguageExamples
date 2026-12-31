# Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no number format spec, so fmt() builds the 6-decimal text from the rounded integer value x * 10^6.
from std.math import sqrt

comptime Mat = List[List[Float64]]


def zeros(m: Int, n: Int) -> Mat:
    var a = Mat()
    for _ in range(m):
        a.append(List[Float64](length=n, fill=0.0))
    return a^


def eye(n: Int) -> Mat:
    var a = zeros(n, n)
    for i in range(n):
        a[i][i] = 1.0
    return a^


def matmul(a: Mat, b: Mat) -> Mat:
    var c = zeros(len(a), len(b[0]))
    for i in range(len(a)):
        for j in range(len(b[0])):
            for k in range(len(b)):
                c[i][j] += a[i][k] * b[k][j]
    return c^


# H = I - 2/(v^T v) v v^T, with v = a / (a0 + sign(a0) |a|) and v0 = 1
def make_householder(a: List[Float64]) -> Mat:
    var s = 0.0
    for x in a:
        s += x * x
    var norm = sqrt(s)
    var d = a[0] + (norm if a[0] >= 0.0 else -norm)
    var v = List[Float64]()
    for x in a:
        v.append(x / d)
    v[0] = 1.0
    var vv = 0.0
    for x in v:
        vv += x * x
    var h = eye(len(a))
    for i in range(len(a)):
        for j in range(len(a)):
            h[i][j] -= (2.0 / vv) * v[i] * v[j]
    return h^


def qr(a0: Mat) -> Tuple[Mat, Mat]:
    var m = len(a0)
    var n = len(a0[0])
    var a = a0.copy()
    var q = eye(m)
    var iters = n - 1 if m == n else n
    for i in range(iters):
        var h = eye(m)
        var col = List[Float64]()
        for r in range(i, m):
            col.append(a[r][i])
        var sub = make_householder(col)
        for r in range(m - i):
            for c in range(m - i):
                h[i + r][i + c] = sub[r][c]
        q = matmul(q, h)
        a = matmul(h, a)
    return (q^, a^)


def lsqr(a: Mat, b: List[Float64]) -> List[Float64]:
    var res = qr(a)
    var q = res[0].copy()
    var r = res[1].copy()
    var n = len(r[0])
    var qtb = List[Float64](length=n, fill=0.0)
    for i in range(n):
        var s = 0.0
        for k in range(len(q)):
            s += q[k][i] * b[k]
        qtb[i] = s
    var x = List[Float64](length=n, fill=0.0)
    for i in range(n - 1, -1, -1):
        var s = 0.0
        for j in range(i + 1, n):
            s += r[i][j] * x[j]
        x[i] = (qtb[i] - s) / r[i][i]
    return x^


def polyfit(x: List[Float64], y: List[Float64], n: Int) -> List[Float64]:
    var a = zeros(len(x), n + 1)
    for i in range(len(x)):
        var p = 1.0
        for j in range(n + 1):
            a[i][j] = p
            p *= x[i]
    return lsqr(a, y)


# Python repr of round(x, 6); -0.0 shows as 0.0
def fmt(x: Float64) -> String:
    var scaled = Int(round(x * 1000000.0))
    var neg = scaled < 0
    var u = -scaled if neg else scaled
    var ip = u // 1000000
    var fp = String(u % 1000000)
    while fp.byte_length() < 6:
        fp = "0" + fp
    var keep = 6
    while keep > 1 and fp[byte = keep - 1 : keep] == "0":
        keep -= 1
    var out = String(ip) + "." + String(fp[byte=0:keep])
    if neg:
        out = "-" + out
    return out^


def show_row(row: List[Float64]):
    var parts = List[String]()
    for v in row:
        parts.append(fmt(v))
    print("[" + " ".join(parts) + "]")


def show(m: Mat):
    for row in m:
        show_row(row)


def main():
    var a = zeros(3, 3)
    var data: List[Float64] = [12.0, -51.0, 4.0, 6.0, 167.0, -68.0, -4.0, 24.0, -41.0]
    for i in range(3):
        for j in range(3):
            a[i][j] = data[i * 3 + j]
    var res = qr(a)
    print("q:")
    show(res[0])
    print("r:")
    show(res[1])

    var x: List[Float64] = [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0]
    var y: List[Float64] = [1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0]
    print("\npolyfit:")
    show_row(polyfit(x, y, 2))
