# Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import sys

if __name__ == '__main__':
    sys.set_int_max_str_digits(0)
    y = str(5**4**3**2)
    print ('5**4**3**2 = {}...{} and has {} digits'.format(y[:20], y[-20:], len(y)))
