# Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def dotp(a: List[Int], b: List[Int]) -> Int:
    debug_assert(len(a) == len(b), "Vector sizes must match")
    var total = 0
    for i in range(len(a)):
        total += a[i] * b[i]
    return total


def main():
    var a: List[Int] = [1, 3, -5]
    var b: List[Int] = [4, -2, -1]
    print(dotp(a, b))
