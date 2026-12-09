# Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
from itertools import zip_longest


def beadsort(l):
    # Transpose the rows of beads into poles, then let them fall and read the rows back.
    transposed = list(map(sum, zip_longest(*[[1] * e for e in l], fillvalue=0)))
    return [sum(n > i for n in transposed) for i in range(len(l))]


if __name__ == "__main__":
    x = [5, 3, 1, 7, 4, 1, 1, 20]
    print(" ".join(map(str, x)))
    # the Rosetta Code version returns the list in descending order
    print(" ".join(map(str, reversed(beadsort(x)))))
