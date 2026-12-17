# Rosetta Code: Sorting algorithms/Heapsort - https://rosettacode.org/wiki/Sorting_algorithms/Heapsort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def siftdown(mut lst: List[Int], start: Int, end: Int):
    var root = start
    while True:
        var child = root * 2 + 1
        if child > end:
            break
        if child + 1 <= end and lst[child] < lst[child + 1]:
            child += 1
        if lst[root] < lst[child]:
            var t = lst[root]
            lst[root] = lst[child]
            lst[child] = t
            root = child
        else:
            break


def heapsort(mut lst: List[Int]):
    # heapify
    var start = (len(lst) - 2) // 2
    while start >= 0:
        siftdown(lst, start, len(lst) - 1)
        start -= 1

    var end = len(lst) - 1
    while end > 0:
        var t = lst[end]
        lst[end] = lst[0]
        lst[0] = t
        siftdown(lst, 0, end - 1)
        end -= 1


def main():
    var a: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(a))
    heapsort(a)
    print(" ".join(a))
