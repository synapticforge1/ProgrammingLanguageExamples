# Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no itertools.permutations, so the permutations of the index positions are generated in
# lexicographic order with a next-permutation step (same order as Python's permutations).


def in_order(s: List[Int]) -> Bool:
    for i in range(len(s) - 1):
        if s[i] > s[i + 1]:
            return False
    return True


def next_permutation(mut idx: List[Int]) -> Bool:
    var i = len(idx) - 2
    while i >= 0 and idx[i] >= idx[i + 1]:
        i -= 1
    if i < 0:
        return False
    var j = len(idx) - 1
    while idx[j] <= idx[i]:
        j -= 1
    var t = idx[i]
    idx[i] = idx[j]
    idx[j] = t
    var lo = i + 1
    var hi = len(idx) - 1
    while lo < hi:
        var u = idx[lo]
        idx[lo] = idx[hi]
        idx[hi] = u
        lo += 1
        hi -= 1
    return True


def perm_sort(s: List[Int]) -> List[Int]:
    var idx = List[Int]()
    for i in range(len(s)):
        idx.append(i)
    while True:
        var p = List[Int]()
        for k in range(len(idx)):
            p.append(s[idx[k]])
        if in_order(p):
            return p^
        if not next_permutation(idx):
            return s.copy()


def main():
    var a: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83]
    print(" ".join(a))
    print(" ".join(perm_sort(a)))
