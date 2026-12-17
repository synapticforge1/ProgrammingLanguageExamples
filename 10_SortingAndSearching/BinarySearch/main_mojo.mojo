# Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def binary_search(l: List[Int], value: Int) -> Int:
    var low = 0
    var high = len(l) - 1
    while low <= high:
        var mid = (low + high) // 2
        if l[mid] > value:
            high = mid - 1
        elif l[mid] < value:
            low = mid + 1
        else:
            return mid
    return -1


def binary_search_rec(l: List[Int], value: Int, low: Int = 0, high: Int = -1) -> Int:
    if len(l) == 0:
        return -1
    var hi = high
    if hi == -1:
        hi = len(l) - 1
    if low >= hi:
        if l[low] == value:
            return low
        else:
            return -1
    var mid = (low + hi) // 2
    if l[mid] > value:
        return binary_search_rec(l, value, low, mid - 1)
    elif l[mid] < value:
        return binary_search_rec(l, value, mid + 1, hi)
    else:
        return mid


def report(x: Int, i: Int):
    if i >= 0:
        print(t"{x} is at index {i}.")
    else:
        print(t"{x} is not found.")


def main() raises:
    var a: List[Int] = [-31, 0, 1, 2, 2, 4, 65, 83, 99, 782]
    report(2, binary_search(a, 2))
    report(782, binary_search(a, 782))
    report(5, binary_search_rec(a, 5))
    report(-31, binary_search_rec(a, -31))
