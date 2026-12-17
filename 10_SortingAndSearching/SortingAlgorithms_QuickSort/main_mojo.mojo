# Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def quick_sort(sequence: List[Int]) -> List[Int]:
    if len(sequence) <= 1:
        return sequence.copy()
    var lesser: List[Int] = []
    var equal: List[Int] = []
    var greater: List[Int] = []
    var pivot = sequence[0]
    for element in sequence:
        if element < pivot:
            lesser.append(element)
        elif element > pivot:
            greater.append(element)
        else:
            equal.append(element)
    var result = quick_sort(lesser)
    result.extend(equal.copy())
    result.extend(quick_sort(greater))
    return result^


def main():
    var a: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(a))
    a = quick_sort(a)
    print(" ".join(a))
