# Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
# Transliterated from main_v.v (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# One-sided Jacobi method, needs m >= n (matrices are flat lists, row i and column j at i * n + j). Convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it).
# Mojo has no "%.14g" formatter, so the D74 rounding (14 significant digits, ties to even) is done by hand: scale by a
# power of ten (built by repeated multiplication, because ** is not exact) so 14 digits stay before the point, round half even, scale back;
# String(Float64) then gives the shortest form with ".0" on a whole number, like Python's repr.
# Mojo fuses a multiply and an add into one FMA, which changes last digits, so each product goes through keep() first, as in the other languages.
from std.math import sqrt, floor
from std.benchmark import keep


def round14(x: Float64) -> Float64:
    if x == 0.0:
        return 0.0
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


def fabs(x: Float64) -> Float64:
    return x if x >= 0.0 else -x


def mul(a: Float64, b: Float64) -> Float64:
    var p = a * b
    keep(p)
    return p


struct Svd(Copyable, Movable):
    var u: List[Float64]
    var sigma: List[Float64]
    var vt: List[Float64]

    def __init__(out self, var u: List[Float64], var sigma: List[Float64], var vt: List[Float64]):
        self.u = u^
        self.sigma = sigma^
        self.vt = vt^


# a = u * diag(sigma) * vt, with u (m x n), sigma (n values) and vt (n x n)
def svd(a: List[Float64], m: Int, n: Int) -> Svd:
    var w = a.copy()
    var v = List[Float64](length=n * n, fill=0.0)
    for i in range(n):
        v[i * n + i] = 1.0
    for _ in range(100):
        var off = 0.0
        for p in range(n - 1):
            for q in range(p + 1, n):
                var alpha = 0.0
                var beta = 0.0
                var gamma = 0.0
                for i in range(m):
                    alpha += mul(w[i * n + p], w[i * n + p])
                    beta += mul(w[i * n + q], w[i * n + q])
                    gamma += mul(w[i * n + p], w[i * n + q])
                off = max(off, fabs(gamma))
                if alpha == 0.0 or beta == 0.0 or fabs(gamma) <= 1e-14 * sqrt(mul(alpha, beta)):
                    continue
                var zeta = (beta - alpha) / (2.0 * gamma)
                var tt = 1.0 / (fabs(zeta) + sqrt(1.0 + mul(zeta, zeta)))
                var t = -tt if zeta < 0.0 else tt
                var c = 1.0 / sqrt(1.0 + mul(t, t))
                var s = c * t
                for i in range(m):
                    var wp = w[i * n + p]
                    var wq = w[i * n + q]
                    w[i * n + p] = mul(c, wp) - mul(s, wq)
                    w[i * n + q] = mul(s, wp) + mul(c, wq)
                for i in range(n):
                    var vp = v[i * n + p]
                    var vq = v[i * n + q]
                    v[i * n + p] = mul(c, vp) - mul(s, vq)
                    v[i * n + q] = mul(s, vp) + mul(c, vq)
        if off < 1e-13:
            break
    var sg = List[Float64](length=n, fill=0.0)
    var uu = List[Float64](length=m * n, fill=0.0)
    for j in range(n):
        var norm = 0.0
        for i in range(m):
            norm += mul(w[i * n + j], w[i * n + j])
        sg[j] = sqrt(norm)
        if sg[j] > 0.0:
            for i in range(m):
                uu[i * n + j] = w[i * n + j] / sg[j]
    # order of the columns by singular value, descending (insertion sort, stable)
    var order = List[Int](length=n, fill=0)
    for j in range(n):
        var k = j
        while k > 0 and sg[order[k - 1]] < sg[j]:
            order[k] = order[k - 1]
            k -= 1
        order[k] = j
    var u = List[Float64](length=m * n, fill=0.0)
    var vt = List[Float64](length=n * n, fill=0.0)
    var sigma = List[Float64](length=n, fill=0.0)
    for nj in range(n):
        var oj = order[nj]
        sigma[nj] = sg[oj]
        for i in range(m):
            u[i * n + nj] = uu[i * n + oj]
        for i in range(n):
            vt[nj * n + i] = v[i * n + oj]
    for j in range(n):
        var first = 0.0
        for i in range(m):
            if fabs(u[i * n + j]) > 1e-9:
                first = u[i * n + j]
                break
        if first < 0.0:
            for i in range(m):
                u[i * n + j] = -u[i * n + j]
            for i in range(n):
                vt[j * n + i] = -vt[j * n + i]
    return Svd(u^, sigma^, vt^)


def rows_text(a: List[Float64], rows: Int, n: Int):
    for i in range(rows):
        var s = String("[")
        for j in range(n):
            if j > 0:
                s += ", "
            s += fmt(a[i * n + j])
        s += "]"
        print(s)


def main():
    var d0: List[Float64] = [3.0, 0.0, 4.0, 5.0]
    var d1: List[Float64] = [1.0, 2.0, 4.0, 5.0, 5.0, 3.0]
    for idx in range(2):
        var m = 2 if idx == 0 else 3
        var n = 2
        var a = d0.copy() if idx == 0 else d1.copy()
        var r = svd(a, m, n)
        if idx > 0:
            print("")
        print("A (" + String(m) + " x " + String(n) + "):")
        rows_text(a, m, n)
        print("\nU Factor:")
        rows_text(r.u, m, n)
        print("\nSingular Values:")
        rows_text(r.sigma, 1, n)
        print("\nVT Factor:")
        rows_text(r.vt, n, n)
        var err = 0.0
        for i in range(m):
            for j in range(n):
                var total = 0.0
                for k in range(n):
                    total += mul(mul(r.u[i * n + k], r.sigma[k]), r.vt[k * n + j])
                err = max(err, fabs(total - a[i * n + j]))
        print("\nU * Sigma * VT reproduces A: " + ("yes" if err < 1e-12 else "no"))
