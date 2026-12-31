# Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no format spec for floats: fmt10 writes a value as %10.6f by hand (scale by 1e6, round half up, pad).

# Matrices are flat lists in row-major order (rows x cols).

# reduced row echelon form, in place
def to_reduced_row_echelon_form(mut m: List[Float64], row_count: Int, col_count: Int):
    var lead = 0
    for r in range(row_count):
        if col_count <= lead:
            return
        var i = r
        while m[i * col_count + lead] == 0:
            i += 1
            if row_count == i:
                i = r
                lead += 1
                if col_count == lead:
                    return
        for j in range(col_count):
            var t = m[i * col_count + j]
            m[i * col_count + j] = m[r * col_count + j]
            m[r * col_count + j] = t
        var div = m[r * col_count + lead]
        if div != 0:
            for j in range(col_count):
                m[r * col_count + j] /= div
        for k in range(row_count):
            if k != r:
                var mult = m[k * col_count + lead]
                for j in range(col_count):
                    m[k * col_count + j] -= m[r * col_count + j] * mult
        lead += 1


def inverse(m: List[Float64], n: Int) -> List[Float64]:
    var aug = List[Float64](length=n * 2 * n, fill=0.0)
    for i in range(n):
        for j in range(n):
            aug[i * 2 * n + j] = m[i * n + j]
        # augment by identity matrix to the right
        aug[i * 2 * n + i + n] = 1.0
    to_reduced_row_echelon_form(aug, n, 2 * n)
    var inv = List[Float64](length=n * n, fill=0.0)
    for i in range(n):
        for j in range(n):
            inv[i * n + j] = aug[i * 2 * n + j + n]
    return inv^


def fmt10(x: Float64) -> String:
    var a = x
    var sign = String("")
    if x < 0:
        a = -x
        sign = "-"
    var v = Int(a * 1000000.0 + 0.5)
    var fp = String(v % 1000000)
    while fp.byte_length() < 6:
        fp = "0" + fp
    var s = sign + String(v // 1000000) + "." + fp
    while s.byte_length() < 10:
        s = " " + s
    return s


def printf(m: List[Float64], n: Int, title: String):
    print(title)
    print()
    for r in range(n):
        var line = String("[[") if r == 0 else String(" [")
        for c in range(n):
            if c > 0:
                line += " "
            line += fmt10(m[r * n + c])
        line += "]]" if r == n - 1 else "]"
        print(line)
    print()


def main():
    var a: List[Float64] = [1.0, 2.0, 3.0, 4.0, 1.0, 6.0, 7.0, 8.0, 9.0]
    printf(inverse(a, 3), 3, "Inverse of A is :")

    var b: List[Float64] = [2.0, -1.0, 0.0, -1.0, 2.0, -1.0, 0.0, -1.0, 2.0]
    printf(inverse(b, 3), 3, "Inverse of B is :")
