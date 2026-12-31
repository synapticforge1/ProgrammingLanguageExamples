# Rosetta Code: Identity matrix - https://rosettacode.org/wiki/Identity_matrix
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def identity_matrix(n: Int) -> List[List[Int]]:
    var rows: List[List[Int]] = []
    for x in range(n):
        var row: List[Int] = []
        for y in range(n):
            row.append(1 if x == y else 0)
        rows.append(row^)
    return rows^


def main():
    var matrix = identity_matrix(5)
    print()
    print("Identity_Matrix_n5: ")
    print()
    for row in matrix:
        print(String(row))
