# Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def selection_sort(mut lst: List[Int]):
    for i in range(len(lst)):
        var mn = i
        for j in range(i, len(lst)):
            if lst[j] < lst[mn]:
                mn = j
        var e = lst[i]
        lst[i] = lst[mn]
        lst[mn] = e


def main():
    var a: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(a))
    selection_sort(a)
    print(" ".join(a))
