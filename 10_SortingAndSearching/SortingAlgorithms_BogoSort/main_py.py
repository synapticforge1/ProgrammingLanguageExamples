# Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import random


def bogosort(l):
    while not in_order(l):
        random.shuffle(l)
    return l


def in_order(l):
    return all(l[i] <= l[i + 1] for i in range(len(l) - 1))


if __name__ == "__main__":
    a = [4, 2, 5, 1, 3, 2]
    print(" ".join(map(str, a)))
    bogosort(a)
    print(" ".join(map(str, a)))
