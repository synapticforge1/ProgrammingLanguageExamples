import numpy as np

def print_matrix(a):
    n = int(np.sqrt(a.size))
    for r in range(n):
        s = ", ".join(f"{a[r, c]:.5f}".ljust(9) for c in range(n))
        print(s)

def cholesky(a):
    n = int(np.sqrt(a.size))
    ret = np.zeros((n, n))
    for r in range(n):
        for c in range(r + 1):
            if c == r:
                sum = np.sum(ret[c, :c] ** 2)
                ret[c, c] = np.sqrt(a[c, c] - sum)
            else:
                sum = np.sum(ret[r, :c] * ret[c, :c])
                ret[r, c] = (a[r, c] - sum) / ret[c, c]
    return ret

test1 = np.array([
    [25, 15, -5],
    [15, 18, 0],
    [-5, 0, 11],
])

test2 = np.array([
    [18, 22, 54, 42],
    [22, 70, 86, 62],
    [54, 86, 174, 134],
    [42, 62, 134, 106],
])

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