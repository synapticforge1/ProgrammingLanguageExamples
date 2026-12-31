# /// script
# dependencies = [
#     "numpy>=2.4.1",
# ]
# ///
# Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import numpy as np # type: ignore

def inverse(matrix):
    matrix = np.array(matrix)
    len_matrix = len(matrix)
    assert all(len(row) == len_matrix for row in matrix), "Not a square matrix"
    
    aug = np.zeros((len_matrix, 2 * len_matrix))
    aug[:, :len_matrix] = matrix
    aug[:, len_matrix:] = np.eye(len_matrix)
    
    aug = to_reduced_row_echelon_form(aug)
    inv = aug[:, len_matrix:]
    
    return inv

def to_reduced_row_echelon_form(matrix):
    lead = 0
    row_count, col_count = matrix.shape
    
    for r in range(row_count):
        if col_count <= lead:
            return matrix
        i = r
        while matrix[i][lead] == 0:
            i += 1
            if row_count == i:
                i = r
                lead += 1
                if col_count == lead:
                    return matrix
        
        matrix[i], matrix[r] = matrix[r].copy(), matrix[i].copy()
        
        if matrix[r][lead] != 0:
            div = matrix[r][lead]
            matrix[r] /= div
        
        for k in range(row_count):
            if k != r:
                mult = matrix[k][lead]
                matrix[k] -= matrix[r] * mult
        
        lead += 1
    
    return matrix

def printf(matrix, title):
    print(title)
    np.set_printoptions(precision=6, suppress=True, formatter={'float': lambda x: f"{x:10.6f}"})
    print(np.array(matrix))
    print()

def main():
    a = np.array([
        [1.0, 2.0, 3.0],
        [4.0, 1.0, 6.0],
        [7.0, 8.0, 9.0]
    ])
    printf(inverse(a), "Inverse of A is :\n")

    b = np.array([
        [ 2.0, -1.0,  0.0],
        [-1.0,  2.0, -1.0],
        [ 0.0, -1.0,  2.0]
    ])
    printf(inverse(b), "Inverse of B is :\n")

if __name__ == "__main__":
    main()

