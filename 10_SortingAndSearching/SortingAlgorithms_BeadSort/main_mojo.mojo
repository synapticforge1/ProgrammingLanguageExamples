# Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def beadsort(l: List[Int]) -> List[Int]:
    # Transpose the rows of beads into poles, then let them fall and read the rows back.
    var width = 0
    for e in l:
        if e > width:
            width = e
    var transposed = List[Int]()
    for _ in range(width):
        transposed.append(0)
    for e in l:
        for j in range(e):
            transposed[j] += 1
    var result = List[Int]()
    for i in range(len(l)):
        var count = 0
        for n in transposed:
            if n > i:
                count += 1
        result.append(count)
    return result^


def main():
    var x: List[Int] = [5, 3, 1, 7, 4, 1, 1, 20]
    print(" ".join(x))
    # the Rosetta Code version returns the list in descending order
    var s = beadsort(x)
    var rev = List[Int]()
    for i in range(len(s)):
        rev.append(s[len(s) - 1 - i])
    print(" ".join(rev))
