# Rosetta Code: Sorting algorithms/Insertion sort - https://rosettacode.org/wiki/Sorting_algorithms/Insertion_sort
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def insertion_sort(L):
    for i in range(1, len(L)):
        j = i-1 
        key = L[i]
        while j >= 0 and L[j] > key:
           L[j+1] = L[j]
           j -= 1
        L[j+1] = key


if __name__ == "__main__":
    a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(map(str, a)))
    insertion_sort(a)
    print(" ".join(map(str, a)))
