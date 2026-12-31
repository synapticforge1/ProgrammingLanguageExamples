# /// script
# dependencies = [
#     "numpy>=2.4.0",
# ]
# ///
# Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

import numpy as np # pyright: ignore[reportMissingImports]

# version 1.1.3

Vector = np.ndarray
Matrix = np.ndarray

def johnson_trotter(n):
    p = np.arange(n)  # permutation
    q = np.arange(n)  # inverse permutation
    d = np.full(n, -1)  # direction = 1 or -1
    sign = 1
    perms = []
    signs = []

    def permute(k):
        nonlocal sign
        if k >= n:
            perms.append(p.copy())
            signs.append(sign)
            sign *= -1
            return
        permute(k + 1)
        for i in range(k):
            z = p[q[k] + d[k]]
            p[q[k]] = z
            p[q[k] + d[k]] = k
            q[z] = q[k]
            q[k] += d[k]
            permute(k + 1)
        d[k] *= -1

    permute(0)
    return perms, signs

def determinant(m):
    sigmas, signs = johnson_trotter(len(m))
    sum = 0.0
    for i, sigma in enumerate(sigmas):
        prod = 1.0
        for j, s in enumerate(sigma):
            prod *= m[j][s]
        sum += signs[i] * prod
    return sum

def cramer(m, d):
    divisor = determinant(m)
    numerators = [np.copy(m) for _ in range(len(m))]
    v = np.zeros(len(m))
    for i in range(len(m)):
        for j in range(len(m)):
            numerators[i][j][i] = d[j]
    for i in range(len(m)):
        v[i] = determinant(numerators[i]) / divisor
    return v

def main():
    m = np.array([
        [2.0, -1.0,  5.0,  1.0],
        [3.0,  2.0,  2.0, -6.0],
        [1.0,  3.0,  3.0, -1.0],
        [5.0, -2.0, -3.0,  3.0]
    ])
    d = np.array([-3.0, -32.0, -47.0, 49.0])
    w, x, y, z = cramer(m, d)
    print(f"w = {w}, x = {x}, y = {y}, z = {z}")

if __name__ == "__main__":
    main()

