# Rosetta Code: Sorting algorithms/Merge sort - https://rosettacode.org/wiki/Sorting_algorithms/Merge_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Python's heapq.merge has no Mojo equivalent, so the two-way merge is written by hand.


def merge_sorted(left: List[Int], right: List[Int]) -> List[Int]:
    var out = List[Int]()
    var i = 0
    var j = 0
    while i < len(left) and j < len(right):
        if right[j] < left[i]:
            out.append(right[j])
            j += 1
        else:
            out.append(left[i])
            i += 1
    while i < len(left):
        out.append(left[i])
        i += 1
    while j < len(right):
        out.append(right[j])
        j += 1
    return out^


def merge_sort(m: List[Int]) -> List[Int]:
    if len(m) <= 1:
        return m.copy()

    var middle = len(m) // 2
    var left = List[Int]()
    var right = List[Int]()
    for k in range(middle):
        left.append(m[k])
    for k in range(middle, len(m)):
        right.append(m[k])

    var sl = merge_sort(left)
    var sr = merge_sort(right)
    return merge_sorted(sl, sr)


def main():
    var a: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(a))
    print(" ".join(merge_sort(a)))
