# Rosetta Code: Sort an integer array - https://rosettacode.org/wiki/Sort_an_integer_array
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def show(nums: List[Int]):
    var parts = List[String]()
    for n in nums:
        parts.append(String(n))
    print(" ".join(parts))


def main():
    var nums: List[Int] = [2, 4, 3, 1, 2]
    show(nums)
    sort(nums)
    show(nums)
