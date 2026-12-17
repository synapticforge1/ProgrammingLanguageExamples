# Rosetta Code: Sorting algorithms/Pancake sort - https://rosettacode.org/wiki/Sorting_algorithms/Pancake_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def reverse_prefix(mut data: List[Int], n: Int):
    var i = 0
    var j = n - 1
    while i < j:
        var t = data[i]
        data[i] = data[j]
        data[j] = t
        i += 1
        j -= 1


def pancakesort(mut data: List[Int]):
    if len(data) <= 1:
        return
    var size = len(data)
    while size > 1:
        var maxindex = 0
        for i in range(size):
            if data[i] > data[maxindex]:
                maxindex = i
        if maxindex + 1 != size:
            # This indexed max needs moving
            if maxindex != 0:
                # Flip the max item to the left
                reverse_prefix(data, maxindex + 1)
            # Flip it into its final position
            reverse_prefix(data, size)
        size -= 1


def main():
    var data: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(data))
    pancakesort(data)
    print(" ".join(data))
