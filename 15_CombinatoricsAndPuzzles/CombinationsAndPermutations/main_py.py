# Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import math

def perm(n: float, k: float) -> float:
    result = 1.0
    i = 0.0
    while i < k:
        result *= n - i
        i += 1.0
    return result

def comb(n: float, k: float) -> float:
    return perm(n, k) / perm(k, k)

if __name__ == "__main__":
    P = 12.0
    C = 60.0
    j = 1.0
    k = 10.0
    while j < P:
        print(f"P({P},{j}) = {math.floor(perm(P, j))}")
        j += 1.0
    while k < C:
        print(f"C({C},{k}) = {math.floor(comb(C, k))}")
        k += 10.0
