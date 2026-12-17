# Rosetta Code: Sorting algorithms/Cocktail sort with shifting bounds - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort_with_shifting_bounds
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def sort_array(mut a: List[Int]):
    var begin_idx = 0
    var end_idx = len(a) - 1

    while begin_idx <= end_idx:
        var new_begin_idx = end_idx
        var new_end_idx = begin_idx
        for ii in range(begin_idx, end_idx):
            if a[ii] > a[ii + 1]:
                var t = a[ii]
                a[ii] = a[ii + 1]
                a[ii + 1] = t
                new_end_idx = ii

        end_idx = new_end_idx

        var ii = end_idx
        while ii >= begin_idx:
            if a[ii] > a[ii + 1]:
                var t = a[ii]
                a[ii] = a[ii + 1]
                a[ii + 1] = t
                new_begin_idx = ii
            ii -= 1

        begin_idx = new_begin_idx + 1


def main():
    var a: List[Int] = [7, 6, 5, 9, 8, 4, 3, 1, 2, 0]
    print(" ".join(a))
    sort_array(a)
    print(" ".join(a))
