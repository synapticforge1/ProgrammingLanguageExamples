# Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no format spec, so "%9.5f" is written by hand: scale by 100000, round, split into whole and fraction digits.
from std.math import sqrt, floor


def fmt5(x: Float64) -> String:
    var a = -x if x < 0.0 else x
    var n = Int(floor(a * 100000.0 + 0.5))
    var f = String(n % 100000)
    while f.byte_length() < 5:
        f = "0" + f
    var s = String(n // 100000) + "." + f
    if x < 0.0:
        s = "-" + s
    while s.byte_length() < 9:
        s = " " + s
    return s


def print_matrix(a: List[List[Float64]]):
    for row in a:
        var line = String("")
        for c in range(len(row)):
            if c > 0:
                line += ", "
            line += fmt5(row[c])
        print(line)


def cholesky(a: List[List[Float64]]) -> List[List[Float64]]:
    var n = len(a)
    var ret: List[List[Float64]] = []
    for _ in range(n):
        ret.append(List[Float64](length=n, fill=0.0))
    for r in range(n):
        for c in range(r + 1):
            var s = 0.0
            if c == r:
                for i in range(c):
                    s += ret[c][i] * ret[c][i]
                ret[c][c] = sqrt(a[c][c] - s)
            else:
                for i in range(c):
                    s += ret[r][i] * ret[c][i]
                ret[r][c] = (a[r][c] - s) / ret[c][c]
    return ret^


def main():
    var test1: List[List[Float64]] = [
        [25.0, 15.0, -5.0],
        [15.0, 18.0, 0.0],
        [-5.0, 0.0, 11.0],
    ]
    var test2: List[List[Float64]] = [
        [18.0, 22.0, 54.0, 42.0],
        [22.0, 70.0, 86.0, 62.0],
        [54.0, 86.0, 174.0, 134.0],
        [42.0, 62.0, 134.0, 106.0],
    ]

    var chol1 = cholesky(test1)
    var chol2 = cholesky(test2)

    print("Test 1: ")
    print_matrix(test1)
    print()
    print("Lower Cholesky 1: ")
    print_matrix(chol1)
    print()
    print("Test 2: ")
    print_matrix(test2)
    print()
    print("Lower Cholesky 2: ")
    print_matrix(chol2)
