# Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def counting_sort(a: List[Int], lo: Int, hi: Int) -> List[Int]:
    var cnt = List[Int]()
    for _ in range(hi - lo + 1):
        cnt.append(0)
    for x in a:
        cnt[x - lo] += 1
    var out = List[Int]()
    for i in range(len(cnt)):
        for _ in range(cnt[i]):
            out.append(i + lo)
    return out^


def main():
    var a: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(a))
    var lo = a[0]
    var hi = a[0]
    for x in a:
        if x < lo:
            lo = x
        if x > hi:
            hi = x
    var b = counting_sort(a, lo, hi)
    print(" ".join(b))
