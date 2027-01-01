# Original example from this collection (not a Rosetta Code task): Exponential search
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def binary_search(lys: Span[Int, _], val: Int) -> Int:
    var first = 0
    var last = len(lys) - 1
    var index = -1
    while first <= last and index == -1:
        var mid = (first + last) // 2
        if lys[mid] == val:
            index = mid
        elif val < lys[mid]:
            last = mid - 1
        else:
            first = mid + 1
    return index


def exponential_search(lys: List[Int], val: Int) -> Int:
    if lys[0] == val:
        return 0
    var index = 1
    while index < len(lys) and lys[index] <= val:
        index *= 2
    return binary_search(lys[: min(index, len(lys))], val)


def show(lys: List[Int], val: Int):
    var index = exponential_search(lys, val)
    if index >= 0:
        print(t"{val}: index {index}")
    else:
        print(t"{val}: not in the list")


def main() raises:
    var numbers: List[Int] = [1, 2, 3, 4, 5, 6, 7, 8]
    print(numbers)
    for val in [3, 1, 8, 0, 9]:
        show(numbers, val)

    var primes: List[Int] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
    print(primes)
    for val in [2, 3, 13, 29, 31, 1, 12, 40]:
        show(primes, val)
