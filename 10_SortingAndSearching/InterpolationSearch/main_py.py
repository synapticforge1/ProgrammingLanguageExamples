# Original example from this collection (not a Rosetta Code task): Interpolation search
# Existing Python version from this collection (written before the 18-language conversion).
# Changed (D93): searches two lists for the first, a middle and the last number and for missing ones; it looked up one number. Equal ends are tested first, because
# the formula divided 0 by 0 when the range had narrowed to one number.
def InterpolationSearch(lys, val):
    low = 0
    high = (len(lys) - 1)
    while low <= high and val >= lys[low] and val <= lys[high]:
        if lys[low] == lys[high]:
            return low  # val lies between two equal numbers, so it is that number
        index = low + int(((float(high - low) / ( lys[high] - lys[low])) * ( val - lys[low])))
        if lys[index] == val:
            return index
        if lys[index] < val:
            low = index + 1;
        else:
            high = index - 1;
    return -1

def show(lys, val):
    index = InterpolationSearch(lys, val)
    print(f"{val}: index {index}" if index >= 0 else f"{val}: not in the list")

numbers = [1, 2, 3, 4, 5, 6, 7, 8]
print(numbers)
for val in [6, 1, 8, 0, 9]:
    show(numbers, val)

primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
print(primes)
for val in [2, 3, 13, 29, 31, 1, 12, 40]:
    show(primes, val)

single = [4]
print(single)
show(single, 4)
