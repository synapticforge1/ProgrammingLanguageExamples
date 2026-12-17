# Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def circle_sort_backend(mut a: List[Int], lo: Int, hi: Int) -> Int:
    """Sort a[lo:hi] in place, returning the number of swaps."""
    var n = hi - lo
    if n < 2:
        return 0
    var swaps = 0
    var m = n // 2
    for i in range(m):
        if a[hi - (i + 1)] < a[lo + i]:
            var t = a[lo + i]
            a[lo + i] = a[hi - (i + 1)]
            a[hi - (i + 1)] = t
            swaps += 1
    if (n & 1) != 0 and a[lo + m] < a[lo + m - 1]:
        var t = a[lo + m]
        a[lo + m] = a[lo + m - 1]
        a[lo + m - 1] = t
        swaps += 1
    var left = circle_sort_backend(a, lo, lo + m)
    var right = circle_sort_backend(a, lo + m, hi)
    return swaps + left + right


def sort_array(mut a: List[Int]):
    while circle_sort_backend(a, 0, len(a)) != 0:
        pass


def main():
    var a: List[Int] = [5, -1, 101, -4, 0, 1, 8, 6, 2, 3]
    print(" ".join(a))
    sort_array(a)
    print(" ".join(a))
