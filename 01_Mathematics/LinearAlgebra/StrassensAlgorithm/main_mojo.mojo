# Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# A matrix is a struct holding its rows, columns and a flat list of Float64; the matrices print like main_py.py
# (whole numbers after rounding).


struct Matrix(Copyable, Movable):
    var rows: Int
    var cols: Int
    var v: List[Float64]

    def __init__(out self, rows: Int, cols: Int):
        self.rows = rows
        self.cols = cols
        self.v = List[Float64](length=rows * cols, fill=0.0)

    def get(self, i: Int, j: Int) -> Float64:
        return self.v[i * self.cols + j]

    def put(mut self, i: Int, j: Int, x: Float64):
        self.v[i * self.cols + j] = x


def from_values(n: Int, vals: List[Float64]) -> Matrix:
    var m = Matrix(n, n)
    for i in range(n * n):
        m.v[i] = vals[i]
    return m^


def add(a: Matrix, b: Matrix) -> Matrix:
    var c = Matrix(a.rows, a.cols)
    for i in range(a.rows * a.cols):
        c.v[i] = a.v[i] + b.v[i]
    return c^


def sub(a: Matrix, b: Matrix) -> Matrix:
    var c = Matrix(a.rows, a.cols)
    for i in range(a.rows * a.cols):
        c.v[i] = a.v[i] - b.v[i]
    return c^


# naive multiplication
def dot(a: Matrix, b: Matrix) -> Matrix:
    var c = Matrix(a.rows, b.cols)
    for i in range(a.rows):
        for j in range(b.cols):
            var total = 0.0
            for k in range(b.rows):
                total += a.get(i, k) * b.get(k, j)
            c.put(i, j, total)
    return c^


# quarter k (0..3: top-left, top-right, bottom-left, bottom-right) of a square matrix
def quarter(m: Matrix, k: Int) -> Matrix:
    var h = m.rows // 2
    var r0 = (k // 2) * h
    var c0 = (k % 2) * h
    var q = Matrix(h, h)
    for i in range(h):
        for j in range(h):
            q.put(i, j, m.get(r0 + i, c0 + j))
    return q^


def block(c11: Matrix, c12: Matrix, c21: Matrix, c22: Matrix) -> Matrix:
    var h = c11.rows
    var m = Matrix(2 * h, 2 * h)
    for i in range(h):
        for j in range(h):
            m.put(i, j, c11.get(i, j))
            m.put(i, j + h, c12.get(i, j))
            m.put(i + h, j, c21.get(i, j))
            m.put(i + h, j + h, c22.get(i, j))
    return m^


def strassen(a: Matrix, b: Matrix) raises -> Matrix:
    var rows = a.rows
    if rows != a.cols or rows != b.rows or rows != b.cols:
        raise Error("matrices must be square and the same shape")
    if rows == 0 or (rows & (rows - 1)) != 0:
        raise Error("shape must be a power of 2")
    if rows == 1:
        return dot(a, b)

    var a11 = quarter(a, 0)
    var a12 = quarter(a, 1)
    var a21 = quarter(a, 2)
    var a22 = quarter(a, 3)
    var b11 = quarter(b, 0)
    var b12 = quarter(b, 1)
    var b21 = quarter(b, 2)
    var b22 = quarter(b, 3)

    var m1 = strassen(add(a11, a22), add(b11, b22))
    var m2 = strassen(add(a21, a22), b11)
    var m3 = strassen(a11, sub(b12, b22))
    var m4 = strassen(a22, sub(b21, b11))
    var m5 = strassen(add(a11, a12), b22)
    var m6 = strassen(sub(a21, a11), add(b11, b12))
    var m7 = strassen(sub(a12, a22), add(b21, b22))

    var c11 = add(sub(add(m1, m4), m5), m7)
    var c12 = add(m3, m5)
    var c21 = add(m2, m4)
    var c22 = add(add(sub(m1, m2), m3), m6)
    return block(c11, c12, c21, c22)


# prints like Python: [[19, 22], [43, 50]]; every value is rounded to a whole number
def show(m: Matrix) -> String:
    var rows: List[String] = []
    for i in range(m.rows):
        var cells: List[String] = []
        for j in range(m.cols):
            cells.append(String(Int(round(m.get(i, j)))))
        rows.append("[" + ", ".join(cells) + "]")
    return "[" + ", ".join(rows) + "]"


def main() raises:
    var a = from_values(2, [1.0, 2.0, 3.0, 4.0])
    var b = from_values(2, [5.0, 6.0, 7.0, 8.0])
    var c = from_values(4, [1.0, 1.0, 1.0, 1.0, 2.0, 4.0, 8.0, 16.0, 3.0, 9.0, 27.0, 81.0, 4.0, 16.0, 64.0, 256.0])
    var d = from_values(
        4,
        [
            4.0, -3.0, 4.0 / 3.0, -1.0 / 4.0,
            -13.0 / 3.0, 19.0 / 4.0, -7.0 / 3.0, 11.0 / 24.0,
            3.0 / 2.0, -2.0, 7.0 / 6.0, -1.0 / 4.0,
            -1.0 / 6.0, 1.0 / 4.0, -1.0 / 6.0, 1.0 / 24.0,
        ],
    )
    var e = from_values(4, [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0, 15.0, 16.0])
    var f = from_values(4, [1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0])

    print("Naive matrix multiplication:")
    print("  a * b = " + show(dot(a, b)))
    print("  c * d = " + show(dot(c, d)))
    print("  e * f = " + show(dot(e, f)))

    print("Strassen's matrix multiplication:")
    print("  a * b = " + show(strassen(a, b)))
    print("  c * d = " + show(strassen(c, d)))
    print("  e * f = " + show(strassen(e, f)))
