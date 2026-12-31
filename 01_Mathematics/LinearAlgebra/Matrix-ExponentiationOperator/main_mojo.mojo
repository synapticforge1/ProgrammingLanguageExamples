# Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def matrix_mul(m1: List[List[Int]], m2: List[List[Int]]) -> List[List[Int]]:
    var result: List[List[Int]] = []
    for r in range(len(m1)):
        var row: List[Int] = []
        for c in range(len(m2[0])):
            var total = 0
            for k in range(len(m1[r])):
                total += m1[r][k] * m2[k][c]
            row.append(total)
        result.append(row^)
    return result^


def identity(size: Int) -> List[List[Int]]:
    var result: List[List[Int]] = []
    for i in range(size):
        var row: List[Int] = []
        for j in range(size):
            row.append(1 if i == j else 0)
        result.append(row^)
    return result^


def matrix_exp(m: List[List[Int]], pow_val: Int) -> List[List[Int]]:
    debug_assert(pow_val >= 0, "Only non-negative, integer powers allowed")
    var accumulator = identity(len(m))
    for _ in range(pow_val):
        accumulator = matrix_mul(accumulator, m)
    return accumulator^


def pad5(cell: Int) -> String:
    var s = String(cell)
    while s.byte_length() < 5:
        s = " " + s
    return s^


def print_table(data: List[List[Int]]):
    for row in data:
        var cells: List[String] = []
        for cell in row:
            cells.append(pad5(cell))
        print(" ".join(cells))


def main():
    var m: List[List[Int]] = [[3, 2], [2, 1]]
    for i in range(11):
        print("\n" + String(i) + ":")
        print_table(matrix_exp(m, i))
