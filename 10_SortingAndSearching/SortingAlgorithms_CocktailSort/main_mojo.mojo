# Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def cocktail_sort(mut a: List[Int]):
    var n = len(a)
    while True:
        for direction in range(2):
            var swapped = False
            if direction == 0:
                for i in range(n - 1):
                    if a[i] > a[i + 1]:
                        var t = a[i]
                        a[i] = a[i + 1]
                        a[i + 1] = t
                        swapped = True
            else:
                for k in range(n - 1):
                    var i = n - 2 - k
                    if a[i] > a[i + 1]:
                        var t = a[i]
                        a[i] = a[i + 1]
                        a[i + 1] = t
                        swapped = True
            if not swapped:
                return


def main():
    var a: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(a))
    cocktail_sort(a)
    print(" ".join(a))
