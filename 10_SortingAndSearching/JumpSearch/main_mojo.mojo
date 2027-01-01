# Original example from this collection (not a Rosetta Code task): Jump search
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.math import sqrt


def jump_search(lys: List[Int], val: Int) -> Int:
    var length = len(lys)
    var jump = Int(sqrt(Float64(length)))
    var left = 0
    var right = 0
    while left < length and lys[left] <= val:
        right = min(length - 1, left + jump)
        if lys[left] <= val and lys[right] >= val:
            break
        left += jump
    if left >= length or lys[left] > val:
        return -1
    right = min(length - 1, right)
    var i = left
    while i <= right and lys[i] <= val:
        if lys[i] == val:
            return i
        i += 1
    return -1


def show(lys: List[Int], val: Int):
    var index = jump_search(lys, val)
    if index >= 0:
        print(t"{val}: index {index}")
    else:
        print(t"{val}: not in the list")


def main():
    var numbers: List[Int] = [1, 2, 3, 4, 5, 6, 7, 8, 9]
    print(numbers)
    for val in [5, 1, 9, 0, 10]:
        show(numbers, val)

    var primes: List[Int] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
    print(primes)
    for val in [2, 3, 13, 29, 31, 1, 12, 40]:
        show(primes, val)
