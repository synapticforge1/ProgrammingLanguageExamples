# Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no format spec ("{:8.2f}" fails), so fmt8 builds "%8.2f" by hand: round to whole hundredths, then pad.


def fmt8(x: Float64) -> String:
    var neg = x < 0.0
    var a = -x if neg else x
    var cents = Int(a * 100.0 + 0.5)
    var frac = cents % 100
    var s = String(cents // 100) + "." + ("0" if frac < 10 else "") + String(frac)
    if neg and cents != 0:
        s = "-" + s
    while s.byte_length() < 8:
        s = " " + s
    return s


def matrix_multiply(a: List[List[Float64]], b: List[List[Float64]]) -> List[List[Float64]]:
    var rows1 = len(a)
    var rows2 = len(b)
    var cols2 = len(b[0])
    var result: List[List[Float64]] = []
    for i in range(rows1):
        var row: List[Float64] = []
        for j in range(cols2):
            var s = 0.0
            for k in range(rows2):
                s += a[i][k] * b[k][j]
            row.append(s)
        result.append(row^)
    return result^


def print_matrix(m: List[List[Float64]]):
    for r in range(len(m)):
        var cells: List[String] = []
        for c in range(len(m[r])):
            cells.append(fmt8(m[r][c]))
        print("[" + ", ".join(cells) + "]")


def main():
    var m1: List[List[Float64]] = [
        [-1.0, 1.0, 4.0],
        [6.0, -4.0, 2.0],
        [-3.0, 5.0, 0.0],
        [3.0, 7.0, -2.0],
    ]
    var m2: List[List[Float64]] = [
        [-1.0, 1.0, 4.0, 8.0],
        [6.0, 9.0, 10.0, 2.0],
        [11.0, -4.0, 5.0, -3.0],
    ]
    print_matrix(matrix_multiply(m1, m2))
