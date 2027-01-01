# Original example from this collection (not a Rosetta Code task): Jump search
# Existing Python version from this collection (written before the 18-language conversion).
# Changed (D93): searches two lists for the first, a middle and the last number and for missing ones; it looked up one number.
import math

def JumpSearch (lys, val):
    length = len(lys)
    jump = int(math.sqrt(length))
    left, right = 0, 0
    while left < length and lys[left] <= val:
        right = min(length - 1, left + jump)
        if lys[left] <= val and lys[right] >= val:
            break
        left += jump;
    if left >= length or lys[left] > val:
        return -1
    right = min(length - 1, right)
    i = left
    while i <= right and lys[i] <= val:
        if lys[i] == val:
            return i
        i += 1
    return -1

def show(lys, val):
    index = JumpSearch(lys, val)
    print(f"{val}: index {index}" if index >= 0 else f"{val}: not in the list")

numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9]
print(numbers)
for val in [5, 1, 9, 0, 10]:
    show(numbers, val)

primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
print(primes)
for val in [2, 3, 13, 29, 31, 1, 12, 40]:
    show(primes, val)
