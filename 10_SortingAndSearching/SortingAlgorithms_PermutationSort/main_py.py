# Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
# Adapted from the Rosetta Code Python solution (GFDL 1.3), rewritten for Python 3 (generator .next() is now next()) and the shared test data. See ATTRIBUTION.md.
from itertools import permutations

in_order = lambda s: all(x <= s[i+1] for i,x in enumerate(s[:-1]))
perm_sort = lambda s: next(p for p in permutations(s) if in_order(p))

if __name__ == "__main__":
    a = [4, 65, 2, -31, 0, 99, 2, 83]
    print(" ".join(map(str, a)))
    print(" ".join(map(str, perm_sort(a))))
