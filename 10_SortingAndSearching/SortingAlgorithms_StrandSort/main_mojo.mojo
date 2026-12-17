# Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def merge_list(a: List[Int], b: List[Int]) -> List[Int]:
    var out = List[Int]()
    var i = 0
    var j = 0
    while i < len(a) and j < len(b):
        if a[i] < b[j]:
            out.append(a[i])
            i += 1
        else:
            out.append(b[j])
            j += 1
    while i < len(a):
        out.append(a[i])
        i += 1
    while j < len(b):
        out.append(b[j])
        j += 1
    return out^


def strand(mut a: List[Int]) -> List[Int]:
    var s = List[Int]()
    s.append(a.pop(0))
    var i = 0
    while i < len(a):
        if a[i] > s[len(s) - 1]:
            s.append(a.pop(i))
        else:
            i += 1
    return s^


def strand_sort(var a: List[Int]) -> List[Int]:
    var out = strand(a)
    while len(a) > 0:
        var s = strand(a)
        out = merge_list(out, s)
    return out^


def main():
    var data: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(data))
    print(" ".join(strand_sort(data.copy())))
