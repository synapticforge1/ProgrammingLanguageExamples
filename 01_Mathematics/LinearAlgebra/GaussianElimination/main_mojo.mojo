# Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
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
# shortest form with ".0" on a whole number, like Python's repr. The unused permutation sign d is left out.
# Mojo fuses a multiply and a subtract into one FMA, which changes the last digits of this ill-conditioned system (the other languages never fuse), so each product goes through keep() first.
from std.math import floor
from std.benchmark import keep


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


def absf(x: Float64) -> Float64:
    return x if x >= 0.0 else -x


# Lower Upper Decomposition (in place); False for a singular matrix
def ludcmp(mut A: List[List[Float64]], mut idx: List[Int]) -> Bool:
    var n = len(A)
    var vv = List[Float64]()  # Scaling information
    for i in range(n):
        var mx = 0.0
        for j in range(n):
            var temp = absf(A[i][j])
            if temp > mx:
                mx = temp
        if mx == 0.0:
            return False  # Singular Matrix!
        vv.append(1.0 / mx)  # Scaling
    var tiny = 1e-20  # in case pivot element is zero
    var i = 0
    while True:
        for j in range(i):
            var sum = A[j][i]
            for k in range(j):
                var pr = A[j][k] * A[k][i]
                keep(pr)
                sum -= pr
            A[j][i] = sum
        var jmax = 0
        var mx = 0.0
        for j in range(i, n):
            var sum = A[j][i]
            for k in range(i):
                var pr = A[j][k] * A[k][i]
                keep(pr)
                sum -= pr
            A[j][i] = sum
            var temp = vv[j] * absf(sum)
            if temp >= mx:
                mx = temp
                jmax = j
        if i <= jmax:
            for j in range(n):
                var temp = A[jmax][j]
                A[jmax][j] = A[i][j]
                A[i][j] = temp
            vv[jmax] = vv[i]
        idx[i] = jmax
        if i == n - 1:
            break
        var t = A[i][i]
        if t == 0.0:
            t = tiny
            A[i][i] = t
        t = 1.0 / t
        for j in range(i + 1, n):
            A[j][i] *= t
        i += 1
    return True


# Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
def lubksb(A: List[List[Float64]], idx: List[Int], mut b: List[Float64]):
    var n = len(idx)
    var ii = -1
    for i in range(n):
        var ix = idx[i]
        var sum = b[ix]
        b[ix] = b[i]
        if ii > -1:
            for j in range(ii, i):
                var pr = A[i][j] * b[j]
                keep(pr)
                sum -= pr
        elif sum != 0.0:
            ii = i
        b[i] = sum
    for i in range(n - 1, -1, -1):
        var sum = b[i]
        for j in range(i + 1, n):
            var pr = A[i][j] * b[j]
            keep(pr)
            sum -= pr
        b[i] = sum / A[i][i]


def main():
    var A: List[List[Float64]] = [
        [1.00, 0.00, 0.00, 0.00, 0.00, 0.00],
        [1.00, 0.63, 0.39, 0.25, 0.16, 0.10],
        [1.00, 1.26, 1.58, 1.98, 2.49, 3.13],
        [1.00, 1.88, 3.55, 6.70, 12.62, 23.80],
        [1.00, 2.51, 6.32, 15.88, 39.90, 100.28],
        [1.00, 3.14, 9.87, 31.01, 97.41, 306.02],
    ]
    var b: List[Float64] = [-0.01, 0.61, 0.91, 0.99, 0.60, 0.02]
    var idx: List[Int] = [0, 0, 0, 0, 0, 0]
    if not ludcmp(A, idx):
        return
    lubksb(A, idx, b)
    var out = String("[")
    for i in range(len(b)):
        if i > 0:
            out += ", "
        out += fmt(b[i])
    print(out + "]")
