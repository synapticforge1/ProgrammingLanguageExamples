# Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def circle_sort_backend(A, L, R):
    """Sort A[L:R] in place, returning the number of swaps."""
    n = R - L
    if n < 2:
        return 0
    swaps = 0
    m = n // 2
    for i in range(m):
        if A[R - (i + 1)] < A[L + i]:
            (A[R - (i + 1)], A[L + i]) = (A[L + i], A[R - (i + 1)])
            swaps += 1
    if (n & 1) and (A[L + m] < A[L + m - 1]):
        (A[L + m - 1], A[L + m]) = (A[L + m], A[L + m - 1])
        swaps += 1
    return swaps + circle_sort_backend(A, L, L + m) + circle_sort_backend(A, L + m, R)


def sort_array(A):
    while circle_sort_backend(A, 0, len(A)):
        pass


if __name__ == "__main__":
    a = [5, -1, 101, -4, 0, 1, 8, 6, 2, 3]
    print(" ".join(map(str, a)))
    sort_array(a)
    print(" ".join(map(str, a)))
