# Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def sum_digits(num: Int, base: Int) -> Int:
    var n = num
    if n < 0:
        n = -n
    var total = 0
    while n >= base:
        total += n % base
        n = n // base
    return total + n


def main():
    print(sum_digits(1, 10))
    print(sum_digits(12345, 10))
    print(sum_digits(-123045, 10))
    print(sum_digits(0xFE, 16))
    print(sum_digits(0xF0E, 16))
