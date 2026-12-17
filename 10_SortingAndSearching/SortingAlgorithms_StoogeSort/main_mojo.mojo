# Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def stoogesort(mut L: List[Int], i: Int, j: Int):
    if L[j] < L[i]:
        var tmp = L[i]
        L[i] = L[j]
        L[j] = tmp
    if j - i > 1:
        var t = (j - i + 1) // 3
        stoogesort(L, i, j - t)
        stoogesort(L, i + t, j)
        stoogesort(L, i, j - t)


def main():
    var data: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(data))
    stoogesort(data, 0, len(data) - 1)
    print(" ".join(data))
