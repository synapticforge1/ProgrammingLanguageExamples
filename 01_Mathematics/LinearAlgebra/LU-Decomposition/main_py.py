# Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from typing import List, Tuple

Vector = List[float]
Matrix = List[Vector]

def matrix_multiply(a: Matrix, b: Matrix) -> Matrix:
    rows1, cols1 = len(a), len(a[0])
    rows2, cols2 = len(b), len(b[0])

    if cols1 != rows2:
        raise ValueError("Matrix dimensions do not match for multiplication")

    result = [[0.0 for _ in range(cols2)] for _ in range(rows1)]

    for i in range(rows1):
        for j in range(cols2):
            for k in range(rows2):
                result[i][j] += a[i][k] * b[k][j]
    return result

def pivotize(m: Matrix) -> Matrix:
    n = len(m)
    im = [[1.0 if i == j else 0.0 for j in range(n)] for i in range(n)]

    for i in range(n):
        max_val = m[i][i]
        row = i
        for j in range(i, n):
            if m[j][i] > max_val:
                max_val = m[j][i]
                row = j
        if i != row:
            im[i], im[row] = im[row], im[i]
    return im

def lu(a: Matrix) -> Tuple[Matrix, Matrix, Matrix]:
    n = len(a)
    l = [[0.0 for _ in range(n)] for _ in range(n)]
    u = [[0.0 for _ in range(n)] for _ in range(n)]
    p = pivotize(a)
    a2 = matrix_multiply(p, a)

    for j in range(n):
        l[j][j] = 1.0
        for i in range(j + 1):
            s1 = sum(u[k][j] * l[i][k] for k in range(i))
            u[i][j] = a2[i][j] - s1
        
        for i in range(j, n):
            s2 = sum(u[k][j] * l[i][k] for k in range(j))
            l[i][j] = (a2[i][j] - s2) / u[j][j]
            
    return l, u, p

def print_matrix(title: str, m: Matrix, fmt_spec: str):
    print(f"\n{title}")
    for row in m:
        row_str = "  ".join(format(x, fmt_spec) for x in row)
        print(f"[ {row_str} ]")

def main():
    # Example 1
    a1 = [[1, 3, 5], [2, 4, 7], [1, 1, 0]]
    l1, u1, p1 = lu(a1)
    print("EXAMPLE 1:-")
    print_matrix("A:", a1, ".0f")
    print_matrix("L:", l1, "7.5f")
    print_matrix("U:", u1, "8.5f")
    print_matrix("P:", p1, ".0f")

    # Example 2
    a2 = [
        [11, 9, 24, 2],
        [1, 5, 2, 6],
        [3, 17, 18, 1],
        [2, 5, 7, 1]
    ]
    l2, u2, p2 = lu(a2)
    print("\nEXAMPLE 2:-")
    print_matrix("A:", a2, "2.0f")
    print_matrix("L:", l2, "7.5f")
    print_matrix("U:", u2, "8.5f")
    print_matrix("P:", p2, ".0f")

if __name__ == "__main__":
    main()