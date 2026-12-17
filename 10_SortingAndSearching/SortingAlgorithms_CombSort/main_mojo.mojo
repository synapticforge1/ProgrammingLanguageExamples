# Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def combsort(mut input: List[Int]):
    var gap = len(input)
    var swaps = True
    while gap > 1 or swaps:
        gap = max(1, Int(Float64(gap) / 1.25))  # minimum gap is 1
        swaps = False
        for i in range(len(input) - gap):
            var j = i + gap
            if input[i] > input[j]:
                var t = input[i]
                input[i] = input[j]
                input[j] = t
                swaps = True


def main():
    var a: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(a))
    combsort(a)
    print(" ".join(a))
