# Rosetta Code: Matrix transposition - https://rosettacode.org/wiki/Matrix_transposition
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def transpose(m: List[List[Int]]) -> List[List[Int]]:
    var t: List[List[Int]] = []
    if len(m) == 0 or len(m[0]) == 0:
        return t^
    var col_count = len(m[0])
    var row_count = len(m)
    for col in range(col_count):
        var r: List[Int] = []
        for row in range(row_count):
            r.append(m[row][col])
        t.append(r^)
    return t^


def print_matrix(label: String, matrix: List[List[Int]]):
    print(label + ":")
    if len(matrix) == 0:
        print("  []")
        return
    for row in matrix:
        print("  " + String(row))
    print()


def main():
    var lls: List[List[Int]] = [[1, 2, 3], [4, 5, 6], [7, 8, 9]]
    print_matrix("Original", lls)
    print_matrix("Transposed", transpose(lls))
