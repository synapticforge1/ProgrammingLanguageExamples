# Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def sum_below_main_diagonal(matrix: List[List[Int]]) -> Int:
    var total = 0
    for row in range(1, len(matrix)):
        for col in range(row):
            total += matrix[row][col]
    return total


def main():
    var matrix: List[List[Int]] = [
        [1, 3, 7, 8, 10],
        [2, 4, 16, 14, 4],
        [3, 1, 9, 18, 11],
        [12, 14, 17, 18, 20],
        [7, 1, 3, 9, 5],
    ]
    print(sum_below_main_diagonal(matrix))
