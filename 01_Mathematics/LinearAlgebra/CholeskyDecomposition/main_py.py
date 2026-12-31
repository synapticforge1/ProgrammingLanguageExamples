# Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import math

def print_matrix(a):
    for row in a:
        print(", ".join(f"{x:9.5f}" for x in row))

def cholesky(a):
    n = len(a)
    ret = [[0.0 for _ in range(n)] for _ in range(n)]
    for r in range(n):
        for c in range(r + 1):
            if c == r:
                sum_val = sum(ret[c][i] ** 2 for i in range(c))
                ret[c][c] = math.sqrt(a[c][c] - sum_val)
            else:
                sum_val = sum(ret[r][i] * ret[c][i] for i in range(c))
                ret[r][c] = (a[r][c] - sum_val) / ret[c][c]
    return ret

if __name__ == "__main__":
    test1 = [
        [25.0, 15.0, -5.0],
        [15.0, 18.0, 0.0],
        [-5.0, 0.0, 11.0]
    ]

    test2 = [
        [18.0, 22.0, 54.0, 42.0],
        [22.0, 70.0, 86.0, 62.0],
        [54.0, 86.0, 174.0, 134.0],
        [42.0, 62.0, 134.0, 106.0]
    ]

    chol1 = cholesky(test1)
    chol2 = cholesky(test2)

    print("Test 1: ")
    print_matrix(test1)
    print()
    print("Lower Cholesky 1: ")
    print_matrix(chol1)
    print()
    print("Test 2: ")
    print_matrix(test2)
    print()
    print("Lower Cholesky 2: ")
    print_matrix(chol2)