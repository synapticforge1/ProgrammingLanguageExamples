# Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no bisect or heapq, so the binary search over the pile tops and the k-way merge are written by hand.


def patience_sort(mut n: List[Int]):
    var piles = List[List[Int]]()
    # sort into piles: binary search (bisect_left) over the top card of each pile
    for x in n:
        var lo = 0
        var hi = len(piles)
        while lo < hi:
            var mid = (lo + hi) // 2
            if piles[mid][len(piles[mid]) - 1] < x:
                lo = mid + 1
            else:
                hi = mid
        if lo != len(piles):
            piles[lo].append(x)
        else:
            var p = List[Int]()
            p.append(x)
            piles.append(p^)

    # merge: repeatedly take the smallest top card (each pile is read from its end)
    var out = List[Int]()
    var total = len(n)
    while len(out) < total:
        var best = -1
        for i in range(len(piles)):
            if len(piles[i]) == 0:
                continue
            if best == -1 or piles[i][len(piles[i]) - 1] < piles[best][len(piles[best]) - 1]:
                best = i
        out.append(piles[best].pop())
    n = out^


def main():
    var a: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(a))
    patience_sort(a)
    print(" ".join(a))
