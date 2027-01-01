# Original example from this collection (not a Rosetta Code task): Fibonacci search
# Existing Python version from this collection (written before the 18-language conversion).
# Changed (D93): searches two lists for the first, a middle and the last number and for missing ones; it looked up one number.
def FibonacciSearch(lys, val):
    fibM_minus_2 = 0
    fibM_minus_1 = 1
    fibM = fibM_minus_1 + fibM_minus_2
    while (fibM < len(lys)):
        fibM_minus_2 = fibM_minus_1
        fibM_minus_1 = fibM
        fibM = fibM_minus_1 + fibM_minus_2
    index = -1;
    while (fibM > 1):
        i = min(index + fibM_minus_2, (len(lys)-1))
        if (lys[i] < val):
            fibM = fibM_minus_1
            fibM_minus_1 = fibM_minus_2
            fibM_minus_2 = fibM - fibM_minus_1
            index = i
        elif (lys[i] > val):
            fibM = fibM_minus_2
            fibM_minus_1 = fibM_minus_1 - fibM_minus_2
            fibM_minus_2 = fibM - fibM_minus_1
        else :
            return i
    if(fibM_minus_1 and index < (len(lys)-1) and lys[index+1] == val):
        return index+1;
    return -1

def show(lys, val):
    index = FibonacciSearch(lys, val)
    print(f"{val}: index {index}" if index >= 0 else f"{val}: not in the list")

numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
print(numbers)
for val in [6, 1, 11, 0, 12]:
    show(numbers, val)

primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
print(primes)
for val in [2, 3, 13, 29, 31, 1, 12, 40]:
    show(primes, val)
