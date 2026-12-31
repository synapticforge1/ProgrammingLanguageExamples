# Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no arbitrary-size integer type, but Scalar[DType.uint256] holds 7^73 (205 bits); unsigned values cannot go negative, so
# t = z - r - q >= 0 is tested as z >= r + q first.

comptime Big = Scalar[DType.uint256]


def isqrt(x: Big) -> Big:
    var q: Big = 1
    while q <= x:
        q <<= 2
    var z = x
    var r: Big = 0
    while q > 1:
        q >>= 2
        var s = r + q
        r >>= 1
        if z >= s:
            z = z - s
            r += q
    return r


def commatize(n: Big) -> String:
    var digits = String("")
    var v = n
    while True:
        var d = v % 10
        digits = String(Int(d)) + digits
        v = v // 10
        if v == 0:
            break
    var out = String("")
    var count = digits.byte_length()
    for i in range(count):
        if i > 0 and (count - i) % 3 == 0:
            out += ","
        out += String(digits[byte=i : i + 1])
    return out^


def pad_left(s: String, width: Int) -> String:
    var out = String("")
    for _ in range(width - s.byte_length()):
        out += " "
    return out + s


def main():
    print("The integer square root of integers from 0 to 65 are:")
    var line = String("")
    for i in range(66):
        line += String(Int(isqrt(Big(i)))) + " "
    print(line)

    print("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:")
    print("power                                    7 ^ power                                                 integer square root")
    print("----- --------------------------------------------------------------------------------- -----------------------------------------")
    var pow7: Big = 7
    for i in range(1, 74, 2):
        print(pad_left(String(i), 2) + " " + pad_left(commatize(pow7), 84) + "   " + pad_left(commatize(isqrt(pow7)), 41))
        pow7 *= 49
