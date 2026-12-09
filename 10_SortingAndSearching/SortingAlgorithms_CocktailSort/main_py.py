# Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def cocktailSort(a):
    up = range(len(a) - 1)
    while True:
        for indices in (up, reversed(up)):
            swapped = False
            for i in indices:
                if a[i] > a[i + 1]:
                    a[i], a[i + 1] = a[i + 1], a[i]
                    swapped = True
            if not swapped:
                return


sort_array = cocktailSort


if __name__ == "__main__":
    a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(map(str, a)))
    sort_array(a)
    print(" ".join(map(str, a)))
