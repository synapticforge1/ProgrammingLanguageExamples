# Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def main():
    var numbers: List[Int] = [1, 2, 3, 4]
    var total = 0
    for i in numbers:
        total += i

    var product = 1
    for i in numbers:
        product *= i

    print(total)
    print(product)
