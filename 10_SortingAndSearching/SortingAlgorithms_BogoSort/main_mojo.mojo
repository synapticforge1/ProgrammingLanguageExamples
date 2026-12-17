# Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.random import shuffle


def in_order(l: List[Int]) -> Bool:
    for i in range(len(l) - 1):
        if l[i] > l[i + 1]:
            return False
    return True


def bogosort(mut l: List[Int]):
    while not in_order(l):
        shuffle(l)


def main():
    var a: List[Int] = [4, 2, 5, 1, 3, 2]
    print(" ".join(a))
    bogosort(a)
    print(" ".join(a))
