# /// script
# dependencies = [
#     "numpy>=2.4.0",
# ]
# ///
# Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

import numpy as np # type: ignore

def matrix_multiply(matrix1, matrix2):
    return np.dot(matrix1, matrix2)

def print_matrix(m):
    for row in m:
        # Format each element to match the 8.2f specification
        formatted_row = ", ".join(f"{val:8.2f}" for val in row)
        print(f"[{formatted_row}]")

def main():
    m1 = np.array([
        [-1.0,  1.0,  4.0],
        [ 6.0, -4.0,  2.0],
        [-3.0,  5.0,  0.0],
        [ 3.0,  7.0, -2.0]
    ])
    
    m2 = np.array([
        [-1.0,  1.0,  4.0,  8.0],
        [ 6.0,  9.0, 10.0,  2.0],
        [11.0, -4.0,  5.0, -3.0]
    ])
    
    result = matrix_multiply(m1, m2)
    print_matrix(result)

if __name__ == "__main__":
    main()

