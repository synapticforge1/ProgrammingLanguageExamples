# Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D42): added the library's own demo (hailstone(27) and the longest sequence under 100,000, from hailstone_lib.py's main block) before the client's result.
from collections import Counter

def function_length_frequency(func, hrange):
    return Counter(len(func(n)) for n in hrange).most_common()

if __name__ == '__main__':
    from hailstone_lib import hailstone

    h = hailstone(27)
    print("hailstone(27) has %i elements, starts with %s and ends with %s." % (len(h), h[:4], h[-4:]))
    print("Maximum length %i was found for hailstone(%i) for numbers <100,000" %
          max((len(hailstone(i)), i) for i in range(1,100000)))

    upto = 100000
    hlen, freq = function_length_frequency(hailstone, range(1, upto))[0]
    print("The length of hailstone sequence that is most common for\n"
          "hailstone(n) where 1<=n<%i, is %i. It occurs %i times."
          % (upto, hlen, freq))
