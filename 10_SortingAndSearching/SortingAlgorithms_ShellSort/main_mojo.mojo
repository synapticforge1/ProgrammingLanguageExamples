# Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def shell(mut seq: List[Int]):
    var inc = len(seq) // 2
    while inc != 0:
        for start in range(inc, len(seq)):
            var i = start
            var el = seq[start]
            while i >= inc and seq[i - inc] > el:
                seq[i] = seq[i - inc]
                i -= inc
            seq[i] = el
        if inc == 2:
            inc = 1
        else:
            inc = inc * 5 // 11


def main():
    var data: List[Int] = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
    print(" ".join(data))
    shell(data)
    print(" ".join(data))
