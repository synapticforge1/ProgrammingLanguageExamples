# /// script
# dependencies = [
#     "numpy>=2.4.0",
#     "typing>=3.10.0.0",
# ]
# ///
# Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import numpy as np # pyright: ignore[reportMissingImports]
from typing import List, Tuple

Matrix = List[List[float]]

def johnson_trotter(n: int) -> Tuple[List[List[int]], List[int]]:
    p = list(range(n))  # permutation
    q = list(range(n))  # inverse permutation
    d = [-1] * n  # direction = 1 or -1
    sign = 1
    perms = []
    signs = []

    def permute(k: int):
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

def determinant(m: Matrix) -> float:
    sigmas, signs = johnson_trotter(len(m))
    sum = 0.0
    for sigma, sign in zip(sigmas, signs):
        prod = 1.0
        for j, s in enumerate(sigma):
            prod *= m[j][s]
        sum += sign * prod
    return sum

def permanent(m: Matrix) -> float:
    sigmas, _ = johnson_trotter(len(m))
    sum = 0.0
    for sigma in sigmas:
        prod = 1.0
        for i, s in enumerate(sigma):
            prod *= m[i][s]
        sum += prod
    return sum

def main():
    m1 = [[1.0]]

    m2 = [
        [1.0, 2.0],
        [3.0, 4.0]
    ]

    m3 = [
        [2.0, 9.0, 4.0],
        [7.0, 5.0, 3.0],
        [6.0, 1.0, 8.0]
    ]

    m4 = [
        [1.0,  2.0,  3.0,  4.0],
        [4.0,  5.0,  6.0,  7.0],
        [7.0,  8.0,  9.0, 10.0],     
        [10.0, 11.0, 12.0, 13.0]
    ]      

    matrices = [m1, m2, m3, m4]
    for m in matrices:
        print(f"m{len(m)} -> ")
        print(f"  determinant = {determinant(m)}")
        print(f"  permanent   = {permanent(m)}\n")

if __name__ == "__main__":
    main()

