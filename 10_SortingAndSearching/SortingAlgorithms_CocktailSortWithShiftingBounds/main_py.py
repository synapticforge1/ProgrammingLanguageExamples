# Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def sort_array(A):
    begin_idx = 0
    end_idx = len(A) - 1

    while begin_idx <= end_idx:
        new_begin_idx = end_idx
        new_end_idx = begin_idx
        for ii in range(begin_idx, end_idx):
            if A[ii] > A[ii + 1]:
                A[ii + 1], A[ii] = A[ii], A[ii + 1]
                new_end_idx = ii

        end_idx = new_end_idx

        for ii in range(end_idx, begin_idx - 1, -1):
            if A[ii] > A[ii + 1]:
                A[ii + 1], A[ii] = A[ii], A[ii + 1]
                new_begin_idx = ii

        begin_idx = new_begin_idx + 1


if __name__ == "__main__":
    a = [7, 6, 5, 9, 8, 4, 3, 1, 2, 0]
    print(" ".join(map(str, a)))
    sort_array(a)
    print(" ".join(map(str, a)))
