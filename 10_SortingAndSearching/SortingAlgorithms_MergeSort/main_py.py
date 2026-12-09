# Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
from heapq import merge

def merge_sort(m):
    if len(m) <= 1:
        return m

    middle = len(m) // 2
    left = m[:middle]
    right = m[middle:]

    left = merge_sort(left)
    right = merge_sort(right)
    return list(merge(left, right))


if __name__ == "__main__":
    a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(map(str, a)))
    print(" ".join(map(str, merge_sort(a))))
