# Original example from this collection (not a Rosetta Code task): Interpolation search
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def interpolation_search(lys: List[Int], val: Int) -> Int:
    var low = 0
    var high = len(lys) - 1
    while low <= high and val >= lys[low] and val <= lys[high]:
        if lys[low] == lys[high]:
            return low  # val lies between two equal numbers, so it is that number
        var index = low + Int(Float64(high - low) / Float64(lys[high] - lys[low]) * Float64(val - lys[low]))
        if lys[index] == val:
            return index
        if lys[index] < val:
            low = index + 1
        else:
            high = index - 1
    return -1


def show(lys: List[Int], val: Int):
    var index = interpolation_search(lys, val)
    if index >= 0:
        print(t"{val}: index {index}")
    else:
        print(t"{val}: not in the list")


def main():
    var numbers: List[Int] = [1, 2, 3, 4, 5, 6, 7, 8]
    print(numbers)
    for val in [6, 1, 8, 0, 9]:
        show(numbers, val)

    var primes: List[Int] = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31]
    print(primes)
    for val in [2, 3, 13, 29, 31, 1, 12, 40]:
        show(primes, val)

    var single: List[Int] = [4]
    print(single)
    show(single, 4)
