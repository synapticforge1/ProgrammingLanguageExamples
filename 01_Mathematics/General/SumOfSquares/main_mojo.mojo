# Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def sum_squares(xs: List[Int]) -> Int:
    var total = 0
    for x in xs:
        total += x * x
    return total


def main():
    var nums: List[Int] = [1, 2, 3, 4, 5]
    print(sum_squares(nums))
    var squares = [x**2 for x in nums]
    var total = 0
    for s in squares:
        total += s
    print(total)
    var total2 = 0
    for x in nums:
        total2 += x ** 2
    print(total2)
    var empty: List[Int] = []
    print(sum_squares(empty))
