# Original example from this collection (not a Rosetta Code task): Exponential search
# Existing Python version from this collection (written before the 18-language conversion).
# Changed (D93): searches two lists for the first, a middle and the last number and for missing ones; it looked up one number.
def BinarySearch(lys, val):
    first = 0
    last = len(lys)-1
    index = -1
    while (first <= last) and (index == -1):
        mid = (first+last)//2
        if lys[mid] == val:
            index = mid
        else:
            if val<lys[mid]:
                last = mid -1
            else:
                first = mid +1
    return index

def ExponentialSearch(lys, val):
    if lys[0] == val:
        return 0
    index = 1
    while index < len(lys) and lys[index] <= val:
        index = index * 2
    return BinarySearch(lys[:min(index, len(lys))], val)

def show(lys, val):
    index = ExponentialSearch(lys, val)
    print(f"{val}: index {index}" if index >= 0 else f"{val}: not in the list")

numbers = [1, 2, 3, 4, 5, 6, 7, 8]
print(numbers)
for val in [3, 1, 8, 0, 9]:
    show(numbers, val)

primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
print(primes)
for val in [2, 3, 13, 29, 31, 1, 12, 40]:
    show(primes, val)
