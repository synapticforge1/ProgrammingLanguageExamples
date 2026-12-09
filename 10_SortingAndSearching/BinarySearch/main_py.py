# Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
def binary_search(l, value):
    low = 0
    high = len(l)-1
    while low <= high:
        mid = (low+high)//2
        if l[mid] > value: high = mid-1
        elif l[mid] < value: low = mid+1
        else: return mid
    return -1


def binary_search_rec(l, value, low = 0, high = -1):
    if not l: return -1
    if(high == -1): high = len(l)-1
    if low >= high:
        if l[low] == value: return low
        else: return -1
    mid = (low+high)//2
    if l[mid] > value: return binary_search_rec(l, value, low, mid-1)
    elif l[mid] < value: return binary_search_rec(l, value, mid+1, high)
    else: return mid


def report(x, i):
    if i >= 0:
        print(f"{x} is at index {i}.")
    else:
        print(f"{x} is not found.")


a = [-31, 0, 1, 2, 2, 4, 65, 83, 99, 782]
report(2, binary_search(a, 2))
report(782, binary_search(a, 782))
report(5, binary_search_rec(a, 5))
report(-31, binary_search_rec(a, -31))
