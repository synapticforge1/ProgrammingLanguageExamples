# Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
# Transliterated from main_v.v (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


# solve returns x with a * x = b (a square, non-singular), using
# Gaussian elimination with partial pivoting.
def solve(a: List[List[Float64]], b: List[Float64]) -> List[Float64]:
    var n = len(b)
    var m = a.copy()
    var x = b.copy()
    for col in range(n):
        var piv = col
        for r in range(col + 1, n):
            if abs(m[r][col]) > abs(m[piv][col]):
                piv = r
        if piv != col:
            var row = m[col].copy()
            m[col] = m[piv].copy()
            m[piv] = row^
            var t = x[col]
            x[col] = x[piv]
            x[piv] = t
        for r in range(col + 1, n):
            var factor = m[r][col] / m[col][col]
            for c in range(col, n):
                var v = m[col][c]
                m[r][c] -= factor * v
            var xc = x[col]
            x[r] -= factor * xc
    var res = List[Float64](length=n, fill=0.0)
    for i in range(n - 1, -1, -1):
        var s = x[i]
        for c in range(i + 1, n):
            s -= m[i][c] * res[c]
        res[i] = s / m[i][i]
    return res^


# polyfit returns the coefficients (highest degree first) of the
# polynomial of that degree minimising the squared error on (xs, ys).
def polyfit(xs: List[Float64], ys: List[Float64], degree: Int) -> List[Float64]:
    var m = degree + 1
    # Powers of x, computed once: xp[k][i] = xs[i]^k.
    var xp: List[List[Float64]] = [List[Float64](length=len(xs), fill=1.0)]
    for k in range(1, 2 * degree + 1):
        var row = List[Float64]()
        for i in range(len(xs)):
            row.append(xp[k - 1][i] * xs[i])
        xp.append(row^)
    # Normal equations: a[p][q] = sum_i x_i^(p+q), b[p] = sum_i y_i x_i^p.
    var a = List[List[Float64]]()
    var b = List[Float64]()
    for p in range(m):
        var row = List[Float64]()
        for q in range(m):
            var s = 0.0
            for i in range(len(xs)):
                s += xp[p + q][i]
            row.append(s)
        a.append(row^)
        var s = 0.0
        for i in range(len(ys)):
            s += ys[i] * xp[p][i]
        b.append(s)
    var asc = solve(a, b)  # ascending powers: b[0] + b[1] x + ...
    var desc = List[Float64]()
    for i in range(m - 1, -1, -1):
        desc.append(asc[i])
    return desc^


# One decimal: Mojo has no "%.1f", and String(Float64) of the rounded value gives "3.0".
def fmt(x: Float64) -> String:
    return String(round(x * 10.0) / 10.0)


def main():
    var xs: List[Float64] = [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0]
    var ys: List[Float64] = [1.0, 6.0, 17.0, 34.0, 57.0, 86.0, 121.0, 162.0, 209.0, 262.0, 321.0]
    var s = List[String]()
    for c in polyfit(xs, ys, 2):
        s.append(fmt(c))
    print("Coefficients (High to Low): [" + String(", ").join(s) + "]")
    print("Equation: " + s[0] + "x^2 + " + s[1] + "x + " + s[2])
