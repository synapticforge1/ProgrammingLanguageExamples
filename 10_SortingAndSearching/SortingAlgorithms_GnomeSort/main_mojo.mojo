# Rosetta Code: Sorting algorithms/Gnome sort - https://rosettacode.org/wiki/Sorting_algorithms/Gnome_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def gnomesort(mut a: List[Int]):
    var i = 1
    var j = 2
    var size = len(a)
    while i < size:
        if a[i - 1] <= a[i]:
            i = j
            j += 1
        else:
            var t = a[i - 1]
            a[i - 1] = a[i]
            a[i] = t
            i -= 1
            if i == 0:
                i = j
                j += 1


def main():
    var a: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(a))
    gnomesort(a)
    print(" ".join(a))
